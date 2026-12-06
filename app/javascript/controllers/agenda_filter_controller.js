import { Controller } from "@hotwired/stimulus"

// Agenda filter: glue from a day's room Segmented Control to its slots (docs/design-system.md#glue-controllers).
// Picking a room hides the other rooms' slots and any start time left without one; a slot over the
// whole venue names no rooms and stays. From lg up the other rooms' columns narrow to nothing through
// --agenda-columns, so the picked room takes the width.
export default class AgendaFilterController extends Controller {
  static targets = ["grid", "room", "section", "slot"]
  static values = { all: String }

  // The control's valuechange carries the value it is about to take.
  show(event) {
    const picked = String(event.detail.value)
    const shows = (rooms) => picked === this.allValue || rooms === undefined || rooms.split(" ").includes(picked)

    this.slotTargets.forEach((slot) => { slot.hidden = !shows(slot.dataset.rooms) })
    this.sectionTargets.forEach((section) => {
      section.hidden = section.querySelectorAll("article:not([hidden])").length === 0
    })
    this.roomTargets.forEach((room) => { room.hidden = !shows(room.dataset.room) })

    const columns = this.roomTargets.map((room) => (room.hidden ? "minmax(0, 0fr)" : "minmax(0, 1fr)"))
    this.gridTarget.style.setProperty("--agenda-columns", `auto ${columns.join(" ")}`)
  }
}
