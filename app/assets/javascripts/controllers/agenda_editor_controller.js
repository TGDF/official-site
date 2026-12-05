import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const SCALE_KEY = "agenda-editor-scale"
// How far a pointer travels before a press on a slot or a room becomes a drag instead of a click.
const DRAG_DISTANCE = 4
// The length a session dropped on an empty place starts with; its form can change it.
const SESSION_MINUTES = 30

// Edits one day of the agenda on its grid of five-minute rows. The time scale, kept per browser,
// sets which lines show and what a pointer snaps to, and the selection shows where a drag would put
// something. A drag over the rooms opens a new slot's form; a drag of a slot moves it, or resizes it
// from an edge; a session dragged from the unscheduled ones goes into an empty slot or a new slot's
// form, and a slot dragged onto them gives its session back; a room's name dragged sideways moves
// the room. Changes go through the writer form, and the server still checks each one.
export default class extends Controller {
  static targets = ["line", "lane", "cursor", "selection", "slot", "room", "tray", "writer"]
  static values = { firstMinute: Number, step: Number, day: Number, newSlotUrl: String, frame: String }

  connect() {
    const saved = this.element.querySelector(`input[name=scale][value="${localStorage.getItem(SCALE_KEY)}"]`)
    if (saved) saved.checked = true
    this.drawLines()
  }

  rescale() {
    localStorage.setItem(SCALE_KEY, this.scale)
    this.drawLines()
  }

  // A drag over the rooms: the new slot's rooms and time.
  select(event) {
    if (!this.pressed(event)) return

    this.unpoint()
    const anchor = this.pointAt(event, this.laneTargets.indexOf(event.currentTarget))
    let point = anchor
    const draw = () => this.show(this.spread(anchor, point))
    draw()
    this.track(event, {
      move: (moved) => { point = this.pointAt(moved, point.lane); draw() },
      drop: () => Turbo.visit(this.newSlotUrl(this.spread(anchor, point)), { frame: this.frameValue })
    })
  }

  // A drag of a slot: its body moves it, an edge resizes it, and the unscheduled ones take its session.
  grab(event) {
    if (!this.pressed(event)) return

    const slot = event.currentTarget
    const edge = event.target.closest("[data-edge]")?.dataset.edge
    const from = this.placementOf(slot)
    const anchor = this.pointAt(event, from.lane)
    let point = anchor
    this.track(event, {
      distance: DRAG_DISTANCE,
      move: (moved) => {
        slot.toggleAttribute("data-moving", true)
        point = this.pointAt(moved, point.lane)
        const returning = !edge && slot.dataset.sessionId && this.over(this.trayTarget, moved)
        this.trayTarget.toggleAttribute("data-active", Boolean(returning))
        returning ? this.hide() : this.show(this.reshape(from, edge, anchor, point))
      },
      drop: (moved) => {
        if (!edge && slot.dataset.sessionId && this.over(this.trayTarget, moved)) {
          this.write(slot.dataset.updateUrl, [...this.slotFields(from), ["slot[session_id]", ""]])
        } else {
          this.write(slot.dataset.updateUrl, this.slotFields(this.reshape(from, edge, anchor, point)))
        }
      },
      end: () => {
        slot.removeAttribute("data-moving")
        this.trayTarget.removeAttribute("data-active")
      }
    })
  }

  // A drag of an unscheduled session: into a slot holding none, or onto the rooms for a new slot.
  carry(event) {
    if (!this.pressed(event)) return

    const session = event.currentTarget.dataset.sessionId
    const target = (moved) => {
      const slot = this.slotTargets.find((slot) => !slot.dataset.sessionId && this.over(slot, moved))
      if (slot) return { slot, placement: this.placementOf(slot) }
      if (!this.laneTargets.some((lane) => this.over(lane, moved))) return null

      const { lane, minute } = this.pointAt(moved, 0)
      const startsAt = Math.floor(minute / this.scale) * this.scale
      return { placement: { lane, span: 1, startsAt, endsAt: Math.min(startsAt + SESSION_MINUTES, this.lastMinute) } }
    }
    this.track(event, {
      distance: DRAG_DISTANCE,
      move: (moved) => {
        const found = target(moved)
        found ? this.show(found.placement) : this.hide()
      },
      drop: (moved) => {
        const found = target(moved)
        if (found?.slot) this.write(found.slot.dataset.updateUrl, [...this.slotFields(found.placement), ["slot[session_id]", session]])
        else if (found) Turbo.visit(this.newSlotUrl(found.placement, session), { frame: this.frameValue })
      }
    })
  }

  // A drag of a room's name sideways: the lane it lands on becomes its column.
  lift(event) {
    if (!this.pressed(event)) return

    const room = event.currentTarget
    const from = this.roomTargets.indexOf(room)
    let lane = from
    this.track(event, {
      distance: DRAG_DISTANCE,
      move: (moved) => {
        lane = this.pointAt(moved, lane).lane
        this.show({ lane, span: 1, startsAt: this.firstMinuteValue, endsAt: this.lastMinute }, "")
      },
      drop: () => {
        if (lane !== from) this.write(room.dataset.positionUrl, [["position", lane]])
      }
    })
  }

  // Lets a click on a slot or a room open its form, unless it ended a drag.
  follow(event) {
    if (!this.dragged) return

    event.preventDefault()
    this.dragged = false
  }

  // Marks the scale's step under a mouse, where a click would start a slot; a drag draws its own.
  point(event) {
    if (event.pointerType !== "mouse" || this.tracking) return

    const { lane, minute } = this.pointAt(event, this.laneTargets.indexOf(event.currentTarget))
    const startsAt = Math.floor(minute / this.scale) * this.scale
    this.place(this.cursorTarget, { lane, span: 1, startsAt, endsAt: startsAt + this.scale })
    this.cursorTarget.textContent = clock(startsAt)
  }

  unpoint() {
    this.cursorTarget.hidden = true
  }

  pressed(event) {
    if (event.button !== 0) return false

    event.preventDefault()
    this.dragged = false
    return true
  }

  // Follows one pointer from a press to its release. With a distance, a press that travels less
  // stays a click and nothing moves.
  track(event, { distance = 0, move, drop, end = () => {} }) {
    const element = event.currentTarget
    element.setPointerCapture(event.pointerId)
    this.tracking = true
    let moving = distance === 0
    const onMove = (moved) => {
      if (!moving && Math.hypot(moved.clientX - event.clientX, moved.clientY - event.clientY) < distance) return

      moving = true
      move(moved)
    }
    const finish = (released, commit) => {
      element.removeEventListener("pointermove", onMove)
      element.removeEventListener("pointerup", onUp)
      element.removeEventListener("pointercancel", onCancel)
      this.tracking = false
      this.dragged = distance > 0 && moving
      this.hide()
      end()
      if (commit && moving) drop(released)
    }
    const onUp = (released) => finish(released, true)
    const onCancel = (released) => finish(released, false)
    element.addEventListener("pointermove", onMove)
    element.addEventListener("pointerup", onUp)
    element.addEventListener("pointercancel", onCancel)
  }

  get scale() {
    return Number(this.element.querySelector("input[name=scale]:checked")?.value) || this.stepValue
  }

  get lastMinute() {
    return this.firstMinuteValue + this.lineTargets.length * this.stepValue
  }

  // The lane under the pointer, or the last one it was over, and the five-minute row it is on.
  pointAt(event, lane) {
    const over = this.laneTargets.findIndex((target) => {
      const box = target.getBoundingClientRect()
      return event.clientX >= box.left && event.clientX < box.right
    })
    const box = this.laneTargets[0].getBoundingClientRect()
    const row = Math.floor((event.clientY - box.top) / (box.height / this.lineTargets.length))
    const minute = this.firstMinuteValue + Math.min(Math.max(row, 0), this.lineTargets.length - 1) * this.stepValue
    return { lane: over === -1 ? lane : over, minute }
  }

  over(element, event) {
    const box = element.getBoundingClientRect()
    return event.clientX >= box.left && event.clientX < box.right && event.clientY >= box.top && event.clientY < box.bottom
  }

  placementOf(slot) {
    const { lane, span, startsAt, endsAt } = slot.dataset
    return { lane: Number(lane), span: Number(span), startsAt: Number(startsAt), endsAt: Number(endsAt) }
  }

  // The rooms between two points and their times, widened to the scale.
  spread(anchor, point) {
    const [from, to] = [anchor.minute, point.minute].sort((a, b) => a - b)
    const lane = Math.min(anchor.lane, point.lane)
    return {
      lane,
      span: Math.max(anchor.lane, point.lane) - lane + 1,
      startsAt: Math.floor(from / this.scale) * this.scale,
      endsAt: Math.min(Math.ceil((to + this.stepValue) / this.scale) * this.scale, this.lastMinute)
    }
  }

  // Where a slot goes as the pointer moves from the anchor: the body keeps its length and rooms
  // and snaps to the scale, the bottom edge moves its end, and a side edge takes in or gives up rooms.
  reshape(from, edge, anchor, point) {
    switch (edge) {
      case "bottom": {
        const endsAt = Math.ceil((point.minute + this.stepValue) / this.scale) * this.scale
        return { ...from, endsAt: clamp(endsAt, from.startsAt + this.stepValue, this.lastMinute) }
      }
      case "start": {
        const lane = Math.min(point.lane, from.lane + from.span - 1)
        return { ...from, lane, span: from.lane + from.span - lane }
      }
      case "end":
        return { ...from, span: Math.max(point.lane, from.lane) - from.lane + 1 }
      default: {
        const length = from.endsAt - from.startsAt
        const moved = Math.round((from.startsAt + point.minute - anchor.minute) / this.scale) * this.scale
        const startsAt = clamp(moved, this.firstMinuteValue, this.lastMinute - length)
        const lane = clamp(from.lane + point.lane - anchor.lane, 0, this.laneTargets.length - from.span)
        return { lane, span: from.span, startsAt, endsAt: startsAt + length }
      }
    }
  }

  drawLines() {
    this.lineTargets.forEach((line) => { line.hidden = Number(line.dataset.minute) % this.scale !== 0 })
  }

  show(placement, label = `${clock(placement.startsAt)} – ${clock(placement.endsAt)}`) {
    this.place(this.selectionTarget, placement)
    this.selectionTarget.textContent = label
  }

  hide() {
    this.selectionTarget.hidden = true
  }

  place(element, { lane, span, startsAt, endsAt }) {
    element.style.gridRow = `${this.row(startsAt)} / ${this.row(Math.min(endsAt, this.lastMinute))}`
    element.style.gridColumn = `${lane + 2} / ${lane + 2 + span}`
    element.hidden = false
  }

  row(minute) {
    return (minute - this.firstMinuteValue) / this.stepValue + 2
  }

  roomIds({ lane, span }) {
    return this.laneTargets.slice(lane, lane + span).map((target) => target.dataset.roomId)
  }

  // Every field a slot's update reads, so the rooms and the day are kept as they are sent.
  slotFields(placement) {
    return [
      ["slot[day_id]", this.dayValue],
      ["slot[starts_at]", clock(placement.startsAt)],
      ["slot[ends_at]", clock(placement.endsAt)],
      ...this.roomIds(placement).map((id) => ["slot[room_ids][]", id])
    ]
  }

  newSlotUrl(placement, session) {
    const url = new URL(this.newSlotUrlValue, window.location.href)
    this.slotFields(placement).forEach(([name, value]) => url.searchParams.append(name, value))
    if (session) url.searchParams.set("slot[session_id]", session)
    return url.toString()
  }

  // Sends a change through the writer form, which carries the method and the authenticity token.
  write(url, fields) {
    const form = this.writerTarget
    form.action = url
    form.querySelectorAll("[data-field]").forEach((input) => input.remove())
    fields.forEach(([name, value]) => {
      const input = Object.assign(document.createElement("input"), { type: "hidden", name, value })
      input.dataset.field = ""
      form.append(input)
    })
    form.requestSubmit()
  }
}

function clock(minute) {
  return [Math.floor(minute / 60), minute % 60].map((part) => String(part).padStart(2, "0")).join(":")
}

function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max)
}
