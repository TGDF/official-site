import { Controller } from "@hotwired/stimulus"

// Glue on the sidebar's ui-sdk Collapsible: from lg the sidebar stays beside the page, so the
// collapsible opens there and closes again once the screen narrows; below lg its toggle opens it.
export default class extends Controller {
  connect() {
    this.wide = matchMedia("(min-width: 64rem)")
    this.sync = () => this.element.api.setOpen(this.wide.matches)
    this.wide.addEventListener("change", this.sync)
    if (this.wide.matches) this.sync()
  }

  disconnect() {
    this.wide.removeEventListener("change", this.sync)
  }
}
