import { Controller } from "@hotwired/stimulus"

// Glue on a ui-sdk Dialog that a turbo-frame loaded: once the dialog has closed, by Escape, its
// close part or a press outside it, the frame is emptied, so the next link opens it again.
export default class extends Controller {
  discard({ detail }) {
    if (detail.value) return

    const frame = this.element.closest("turbo-frame")
    if (!frame) return this.element.remove()

    frame.replaceChildren()
  }
}
