import { Controller } from "@hotwired/stimulus"

// Shows and hides a component's panel: the root carries data-open while it shows.
export default class extends Controller {
  static targets = ["button"]

  toggle() {
    this.open = !this.element.hasAttribute("data-open")
  }

  set open(value) {
    this.element.toggleAttribute("data-open", value)
    this.buttonTarget.setAttribute("aria-expanded", value)
  }
}
