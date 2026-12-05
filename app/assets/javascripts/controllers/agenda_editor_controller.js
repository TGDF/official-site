import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const SCALE_KEY = "agenda-editor-scale"

// Edits one day of the agenda on its grid of five-minute rows. The time scale, kept per browser,
// sets which lines show and what a pointer snaps to: hovering a room marks the time a click would
// start at, and a drag shows the range it covers. Letting go opens the new slot's form with its day,
// time and rooms filled in; the server still checks the slot.
export default class extends Controller {
  static targets = ["line", "lane", "cursor", "selection"]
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

  select(event) {
    if (event.button !== 0) return

    event.preventDefault()
    this.unpoint()
    const lane = event.currentTarget
    lane.setPointerCapture(event.pointerId)
    this.anchor = this.pointAt(event, this.laneTargets.indexOf(lane))
    this.pointer = this.anchor
    this.drawSelection()
    lane.addEventListener("pointermove", this.drag)
    lane.addEventListener("pointerup", this.drop, { once: true })
    lane.addEventListener("pointercancel", this.cancel, { once: true })
  }

  // Marks the scale's step under a mouse, where a click would start a slot; a drag draws its own.
  point(event) {
    if (event.pointerType !== "mouse" || this.anchor) return

    const { lane, minute } = this.pointAt(event, this.laneTargets.indexOf(event.currentTarget))
    const startsAt = Math.floor(minute / this.scale) * this.scale
    this.place(this.cursorTarget, startsAt, startsAt + this.scale, lane + 2, 1)
    this.cursorTarget.textContent = clock(startsAt)
  }

  unpoint() {
    this.cursorTarget.hidden = true
  }

  drag = (event) => {
    this.pointer = this.pointAt(event, this.pointer.lane)
    this.drawSelection()
  }

  drop = (event) => {
    const url = this.newSlotUrl()
    this.release(event.currentTarget)
    Turbo.visit(url, { frame: this.frameValue })
  }

  cancel = (event) => {
    this.release(event.currentTarget)
  }

  release(lane) {
    lane.removeEventListener("pointermove", this.drag)
    lane.removeEventListener("pointerup", this.drop)
    lane.removeEventListener("pointercancel", this.cancel)
    this.selectionTarget.hidden = true
    this.anchor = null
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

  // The rooms between the two points and their times, widened to the scale.
  get range() {
    const [from, to] = [this.anchor.minute, this.pointer.minute].sort((a, b) => a - b)
    return {
      lanes: this.laneTargets.slice(Math.min(this.anchor.lane, this.pointer.lane), Math.max(this.anchor.lane, this.pointer.lane) + 1),
      startsAt: Math.floor(from / this.scale) * this.scale,
      endsAt: Math.min(Math.ceil((to + this.stepValue) / this.scale) * this.scale, this.lastMinute)
    }
  }

  drawLines() {
    this.lineTargets.forEach((line) => { line.hidden = Number(line.dataset.minute) % this.scale !== 0 })
  }

  drawSelection() {
    const { lanes, startsAt, endsAt } = this.range
    this.place(this.selectionTarget, startsAt, endsAt, this.laneTargets.indexOf(lanes[0]) + 2, lanes.length)
    this.selectionTarget.textContent = `${clock(startsAt)} – ${clock(endsAt)}`
  }

  place(element, startsAt, endsAt, column, span) {
    element.style.gridRow = `${this.row(startsAt)} / ${this.row(Math.min(endsAt, this.lastMinute))}`
    element.style.gridColumn = `${column} / ${column + span}`
    element.hidden = false
  }

  row(minute) {
    return (minute - this.firstMinuteValue) / this.stepValue + 2
  }

  newSlotUrl() {
    const { lanes, startsAt, endsAt } = this.range
    const url = new URL(this.newSlotUrlValue, window.location.href)
    url.searchParams.set("slot[day_id]", this.dayValue)
    url.searchParams.set("slot[starts_at]", clock(startsAt))
    url.searchParams.set("slot[ends_at]", clock(endsAt))
    lanes.forEach((lane) => url.searchParams.append("slot[room_ids][]", lane.dataset.roomId))
    return url.toString()
  }
}

function clock(minute) {
  return [Math.floor(minute / 60), minute % 60].map((part) => String(part).padStart(2, "0")).join(":")
}
