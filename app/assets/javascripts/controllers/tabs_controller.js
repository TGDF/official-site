import { Controller } from "@hotwired/stimulus"

// A key that selects a route tab follows its link, so the page that arrives puts focus back on the tabs.
let refocus = false

// Glue on ui-sdk Tabs whose tabs are links: ui-sdk moves between them and follows the link, and
// this keeps the keyboard on the tabs across the page load, on the tab the server marked selected.
export default class extends Controller {
  connect() {
    if (!refocus) return

    refocus = false
    this.element.querySelector("ui-tabs-tab > [data-selected]")?.focus()
  }

  follow({ detail: { reason } }) {
    refocus = reason === "list-navigation"
  }
}
