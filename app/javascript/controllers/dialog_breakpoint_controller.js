import { Controller } from "@hotwired/stimulus"

// Dialog breakpoint: a ui-sdk Dialog that stands beside the page from its media query up, leaving the page
// in use, and is a modal sheet below it (docs/design-system.md#glue-controllers). Crossing the breakpoint
// closes it, as it takes its form when it opens. So does leaving the page: Turbo keeps a copy of it, taken
// while the dialog still closes, so on a page returned to the marks of that closing go first.
export default class DialogBreakpointController extends Controller {
  static values = { media: String }

  connect() {
    this.element.querySelectorAll("[data-ending-style]").forEach((part) => {
      part.removeAttribute("data-ending-style")
      part.removeAttribute("inert")
    })
    this.query = matchMedia(this.mediaValue)
    this.follow = () => {
      this.close()
      this.element.presentation = this.query.matches ? "dialog" : "sheet"
      this.element.modal = !this.query.matches
    }
    this.close = () => { this.element.open = false }
    this.query.addEventListener("change", this.follow)
    document.addEventListener("turbo:before-cache", this.close)
    this.follow()
  }

  disconnect() {
    this.query.removeEventListener("change", this.follow)
    document.removeEventListener("turbo:before-cache", this.close)
  }
}
