import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const SCALE_KEY = "agenda-editor-scale"

// Edits one day of the agenda on its grid of five-minute rows. The time scale, kept per browser,
// sets which lines show and what a drag snaps to. A drag over the rooms, or a click on one, opens
// the new slot's form with its day, time and rooms filled in; the server still checks the slot.
export default class extends Controller {
  static targets = ["line", "lane", "selection"]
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
    const lane = event.currentTarget
    lane.setPointerCapture(event.pointerId)
    this.anchor = this.pointAt(event, this.laneTargets.indexOf(lane))
    this.point = this.anchor
    this.drawSelection()
    lane.addEventListener("pointermove", this.drag)
    lane.addEventListener("pointerup", this.drop, { once: true })
    lane.addEventListener("pointercancel", this.cancel, { once: true })
  }

  drag = (event) => {
    this.point = this.pointAt(event, this.point.lane)
    this.drawSelection()
  }

  drop = (event) => {
    this.release(event.currentTarget)
    Turbo.visit(this.newSlotUrl(), { frame: this.frameValue })
  }

  cancel = (event) => {
    this.release(event.currentTarget)
  }

  release(lane) {
    lane.removeEventListener("pointermove", this.drag)
    lane.removeEventListener("pointerup", this.drop)
    lane.removeEventListener("pointercancel", this.cancel)
    this.selectionTarget.hidden = true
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
    const [from, to] = [this.anchor.minute, this.point.minute].sort((a, b) => a - b)
    return {
      lanes: this.laneTargets.slice(Math.min(this.anchor.lane, this.point.lane), Math.max(this.anchor.lane, this.point.lane) + 1),
      startsAt: Math.floor(from / this.scale) * this.scale,
      endsAt: Math.min(Math.ceil((to + this.stepValue) / this.scale) * this.scale, this.lastMinute)
    }
  }

  drawLines() {
    this.lineTargets.forEach((line) => { line.hidden = Number(line.dataset.minute) % this.scale !== 0 })
  }

  drawSelection() {
    const { lanes, startsAt, endsAt } = this.range
    const column = this.laneTargets.indexOf(lanes[0]) + 2
    this.selectionTarget.style.gridRow = `${this.row(startsAt)} / ${this.row(endsAt)}`
    this.selectionTarget.style.gridColumn = `${column} / ${column + lanes.length}`
    this.selectionTarget.hidden = false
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
