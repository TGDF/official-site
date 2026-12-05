import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"
import { clock } from "../elements/agenda_editor"

const SCALE_KEY = "agenda-editor-scale"

// Saves what the agenda editor element changes, and keeps its time scale per browser. Each change
// arrives as an event: a session moved, a slot moved or resized, a slot drawn, a room moved. A
// change to a record goes through the writer form, which carries the method and the authenticity
// token, into the dialog's frame; a new slot opens its form there. The server still checks each one,
// and a save refreshes the editor while a refusal opens the form with the reason.
export default class extends Controller {
  static targets = ["line", "writer"]
  static values = { day: Number, newSlotUrl: String, frame: String }

  async connect() {
    await customElements.whenDefined("ui-segmented-control")
    const saved = localStorage.getItem(SCALE_KEY)
    if (this.scaleControl.querySelector(`ui-segmented-control-item[value="${saved}"]`)) this.scaleControl.value = saved
    this.rescale()
  }

  // The time scale control's valuechange carries the value it is about to take.
  rescale(event) {
    const scale = Number(event?.detail.value ?? this.scale)
    localStorage.setItem(SCALE_KEY, scale)
    this.element.scale = scale
    this.lineTargets.forEach((line) => { line.hidden = Number(line.dataset.minute) % scale !== 0 })
  }

  // A session into a slot, back to the unscheduled ones, or onto a room for a new slot's form.
  placeSession({ detail: { value: to, session, from, at } }) {
    if (to === "tray") {
      const slot = this.slot(from.slice(5))
      this.write(slot.dataset.updateUrl, [...this.slotFields(this.placementOf(slot)), ["slot[session_id]", ""]])
    } else if (to.startsWith("slot:")) {
      const slot = this.slot(to.slice(5))
      this.write(slot.dataset.updateUrl, [...this.slotFields(this.placementOf(slot)), ["slot[session_id]", session]])
    } else if (at) {
      this.openNewSlot(at, session)
    }
  }

  moveSlot({ detail: { value: placement, slot } }) {
    this.write(this.slot(slot).dataset.updateUrl, this.slotFields(placement))
  }

  drawSlot({ detail: { value: placement } }) {
    this.openNewSlot(placement)
  }

  moveRoom({ detail: { value: position, room } }) {
    this.write(this.element.querySelector(`agenda-room[value="${room}"]`).dataset.positionUrl, [["position", position]])
  }

  get scale() {
    return Number(this.scaleControl.value)
  }

  get scaleControl() {
    return this.element.querySelector("ui-segmented-control[name=scale]")
  }

  slot(id) {
    return this.element.querySelector(`agenda-slot[value="${id}"]`)
  }

  placementOf(slot) {
    const [lane, span, startsAt, endsAt] = ["lane", "span", "starts-at", "ends-at"].map((name) => Number(slot.getAttribute(name)))
    return { lane, span, startsAt, endsAt }
  }

  roomIds({ lane, span }) {
    return [...this.element.querySelectorAll("agenda-lane")].slice(lane, lane + span).map((lane) => lane.getAttribute("value"))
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

  openNewSlot(placement, session) {
    const url = new URL(this.newSlotUrlValue, window.location.href)
    this.slotFields(placement).forEach(([name, value]) => url.searchParams.append(name, value))
    if (session) url.searchParams.set("slot[session_id]", session)
    Turbo.visit(url.toString(), { frame: this.frameValue })
  }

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
