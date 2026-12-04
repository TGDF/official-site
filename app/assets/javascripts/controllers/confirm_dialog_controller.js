import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Asks through the alert dialog instead of the browser's confirm for every data-turbo-confirm.
// The confirm button takes the label of the button that was pressed, and Turbo submits only when
// the dialog closes through it; Escape, cancel and a click outside the panel answer no.
export default class extends Controller {
  static targets = ["message", "confirm"]

  connect() {
    this.defaultLabel = this.confirmTarget.textContent
    this.confirmMethod = (message, _form, submitter) => this.ask(message, submitter)
    Turbo.config.forms.confirm = this.confirmMethod
  }

  // A page swap may connect the next page's dialog first, so only this dialog's own hook is removed.
  disconnect() {
    if (Turbo.config.forms.confirm === this.confirmMethod) Turbo.config.forms.confirm = undefined
  }

  ask(message, submitter) {
    this.messageTarget.textContent = message
    this.confirmTarget.textContent = submitter?.textContent.trim() || this.defaultLabel
    this.element.returnValue = ""
    this.element.showModal()
    return new Promise((resolve) => { this.answer = resolve })
  }

  settle() {
    this.answer?.(this.element.returnValue === "confirm")
    this.answer = null
  }

  dismissOnBackdrop(event) {
    const panel = this.element.getBoundingClientRect()
    const inside = event.clientX >= panel.left && event.clientX <= panel.right &&
      event.clientY >= panel.top && event.clientY <= panel.bottom
    if (event.target === this.element && !inside) this.element.close()
  }
}
