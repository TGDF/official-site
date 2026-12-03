import { Controller } from "@hotwired/stimulus"

// A disclosure that also closes on a click outside it.
export default class extends Controller {
  static targets = ["button"]

  connect() {
    this.closeOnOutsideClick = this.close.bind(this)
    document.addEventListener("click", this.closeOnOutsideClick)
  }

  disconnect() {
    document.removeEventListener("click", this.closeOnOutsideClick)
  }

  toggle(event) {
    event.stopPropagation()
    this.open = !this.element.hasAttribute("data-open")
  }

  close(event) {
    if (!this.element.contains(event.target)) this.open = false
  }

  set open(value) {
    this.element.toggleAttribute("data-open", value)
    this.buttonTarget.setAttribute("aria-expanded", value)
  }
}
