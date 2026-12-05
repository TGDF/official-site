import { Controller } from "@hotwired/stimulus"

// Menu breakpoint: a ui-sdk Collapsible whose panel is a row from a breakpoint up, such as the
// site header's menus. From the media query up it opens the collapsible, as a closed panel is hidden;
// crossing back below closes it, so the toggle opens it again (docs/design-system.md#glue-controllers).
export default class MenuBreakpointController extends Controller {
  static values = { media: String }

  connect() {
    this.query = matchMedia(this.mediaValue)
    this.follow = () => this.element.api.setOpen(this.query.matches)
    this.query.addEventListener("change", this.follow)
    if (this.query.matches) this.follow()
  }

  disconnect() {
    this.query.removeEventListener("change", this.follow)
  }
}
