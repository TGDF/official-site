import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"
import { createConfirm } from "@ui-sdk/web/alert-dialog"

// Glue on the ui-sdk Alert Dialog: every data-turbo-confirm asks through it instead of the
// browser's confirm. Each question is the dialog's payload, which fills the message and gives the
// confirm button the label of the button that was pressed; Turbo submits only when the dialog
// closes through confirm.
export default class extends Controller {
  static targets = ["message", "confirm"]

  connect() {
    this.defaultLabel = this.confirmTarget.textContent
    this.confirm = createConfirm()
    this.element.controller = this.confirm.controller
    this.confirmMethod = (message, _form, submitter) =>
      this.confirm({ message, label: submitter?.getAttribute("aria-label") || submitter?.textContent.trim() || this.defaultLabel })
    Turbo.config.forms.confirm = this.confirmMethod
  }

  // A page swap may connect the next page's dialog first, so only this dialog's own hook is removed.
  disconnect() {
    if (Turbo.config.forms.confirm === this.confirmMethod) Turbo.config.forms.confirm = undefined
  }

  fill({ detail: { value } }) {
    if (!value) return

    this.messageTarget.textContent = value.message
    this.confirmTarget.textContent = value.label
  }
}
