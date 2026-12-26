import { Controller } from "@hotwired/stimulus"

// Section status form: glue from the radio groups to the notes of their rows (docs/design-system.md#glue-controllers).
// A row's own `default-value` is what the server has, so a note shows whenever the choice differs from it.
export default class extends Controller {
  static targets = ["group", "original", "noForm", "changed", "count"]
  static values = { presets: Object }

  // The groups may already hold another choice, when the browser or Turbo restores the page.
  groupTargetConnected(group) {
    this.show(group, group.value)
  }

  change({ currentTarget, detail }) {
    this.show(currentTarget, detail.value)
  }

  // A preset fills the groups in as a person would, so each one's change shows its notes.
  apply({ params: { preset } }) {
    const statuses = this.presetsValue[preset]
    this.groupTargets.forEach((group) => group.api.setValue(statuses[group.getAttribute("name")]))
  }

  show(group, status) {
    const row = group.closest("tr")
    this.toggle(this.originalTargets, row, status !== group.getAttribute("default-value"))
    this.toggle(this.noFormTargets, row, status === "call_for_submissions")

    const changes = this.originalTargets.filter((note) => !note.hidden).length
    this.countTarget.textContent = changes
    this.changedTarget.hidden = changes === 0
  }

  toggle(notes, row, shown) {
    const note = notes.find((note) => row.contains(note))
    if (note) note.hidden = !shown
  }
}
