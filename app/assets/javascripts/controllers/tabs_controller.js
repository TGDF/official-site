import { Controller } from "@hotwired/stimulus"

// A key that selects a tab follows its link, so the page that arrives puts focus back on the tabs.
let refocus = false

// Moves between route tabs with the arrow keys, Home and End; a tab is selected as it gets focus.
export default class extends Controller {
  static targets = ["tab"]

  connect() {
    if (!refocus) return

    refocus = false
    this.tabTargets.find((tab) => tab.getAttribute("aria-selected") === "true")?.focus()
  }

  move(event) {
    if (event.altKey || event.ctrlKey || event.metaKey) return

    const index = this.tabTargets.indexOf(event.currentTarget)
    const last = this.tabTargets.length - 1
    const next = {
      ArrowRight: index === last ? 0 : index + 1,
      ArrowLeft: index === 0 ? last : index - 1,
      Home: 0,
      End: last
    }[event.key]
    if (next === undefined) return

    event.preventDefault()
    refocus = true
    this.tabTargets[next].click()
  }
}
