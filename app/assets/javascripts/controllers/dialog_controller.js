import { Controller } from "@hotwired/stimulus"
import { clickedBackdrop } from "../backdrop"

// Shows the dialog as a modal as soon as it appears, so content a turbo-frame loads opens over the
// page. Closing it, by Escape, its close button or a click on the backdrop, empties that frame, so
// the next link into it loads afresh.
export default class extends Controller {
  connect() {
    this.element.showModal()
  }

  close(event) {
    event?.preventDefault()
    this.element.close()
  }

  dismissOnBackdrop(event) {
    if (clickedBackdrop(event, this.element)) this.element.close()
  }

  discard() {
    const frame = this.element.closest("turbo-frame")
    if (!frame) return this.element.remove()

    frame.removeAttribute("src")
    frame.replaceChildren()
  }
}
