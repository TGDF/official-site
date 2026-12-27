import { Controller } from "@hotwired/stimulus"

const TAB = { picks: "picks", favorites: "favorites", carry: "favorites", receive: "favorites" }

// Agenda panel: glue from the buttons and tabs to the page the agenda's Dialog shows
// (docs/design-system.md#glue-controllers). The page in view is the one not `hidden`.
export default class AgendaPanelController extends Controller {
  static targets = ["panel", "tabs", "page"]

  turn({ params }) {
    this.show(params.page)
  }

  choose({ detail }) {
    this.show(detail.value)
  }

  open({ detail }) {
    this.show(detail.page)
    this.panelTarget.open = true
  }

  close() {
    this.panelTarget.open = false
  }

  show(name) {
    this.pageTargets.forEach((page) => { page.hidden = page.dataset.page !== name })
    if (this.hasTabsTarget) this.tabsTarget.value = TAB[name]
    this.dispatch("show")
  }
}
