import { Controller } from "@hotwired/stimulus"

const STORE = "agenda-picks"

// Glue from the panel's Toggle Groups to every day's slots (docs/design-system.md#glue-controllers).
// A session shows when each kind with picks has one of its own among them; a slot naming no rooms is the whole
// venue's. Another room's slots are hidden, and from lg up its column narrows to nothing through
// --agenda-columns, its gap closing through --agenda-gap. A session of another language or tag is
// `data-unmatched="session"`, set back on a wide screen and hidden on a narrow one; while such a pick narrows
// the list a break is `data-unmatched="break"`, hidden on a narrow screen only. The picks stay in the browser for the next visit; each year has its own host, so its own picks.
export default class AgendaFilterController extends Controller {
  static targets = ["day", "grid", "section", "slot", "none", "group", "panel", "count", "clear", "show"]

  async connect() {
    if (!this.hasPanelTarget) return

    await Promise.all(["ui-toggle-group", "ui-dialog"].map((name) => customElements.whenDefined(name)))
    if (!this.element.isConnected) return

    const kept = read()
    this.groupTargets.forEach((group) => {
      const offered = [...group.querySelectorAll("ui-toggle")].map((toggle) => toggle.getAttribute("value"))
      group.value = offered.filter((value) => kept[group.dataset.kind]?.includes(value))
    })
    this.apply()
  }

  // The group's valuechange carries the value it is about to take.
  pick({ currentTarget, detail }) {
    this.apply({ [currentTarget.dataset.kind]: detail.value })
  }

  clear() {
    this.groupTargets.forEach((group) => { group.value = [] })
    this.apply()
  }

  // To the first session that fits, which may be far below on a wide screen.
  show() {
    this.panelTarget.open = false
    const slot = this.slotTargets.find((part) => part.dataset.languages !== undefined && !part.hidden && !("unmatched" in part.dataset))
    const section = this.sectionTargets.find((part) => part.contains(slot))
    const target = section?.getClientRects().length > 0 ? section : slot
    target?.scrollIntoView({ behavior: "smooth", block: "start" })
  }

  apply(changed = {}) {
    const picks = { ...Object.fromEntries(this.groupTargets.map((group) => [group.dataset.kind, [...group.value]])), ...changed }
    const allows = (kind, values) => !picks[kind]?.length || values.some((value) => picks[kind].includes(value))
    const narrowed = ["language", "tag"].some((kind) => picks[kind]?.length > 0)
    let found = 0

    this.dayTargets.forEach((day) => {
      const within = (part) => day.contains(part)
      let fitting = 0
      this.slotTargets.filter(within).forEach((slot) => {
        const { rooms, languages, tags } = slot.dataset
        const session = languages !== undefined
        slot.hidden = rooms !== undefined && !allows("room", words(rooms))
        const fits = session ? allows("language", words(languages)) && allows("tag", words(tags)) : !narrowed
        if (fits) delete slot.dataset.unmatched
        else slot.dataset.unmatched = session ? "session" : "break"
        if (session && fits && !slot.hidden) fitting += 1
      })
      this.sectionTargets.filter(within).forEach((section) => {
        section.hidden = !section.querySelector("article:not([hidden])")
        section.toggleAttribute("data-unmatched", !section.querySelector("article:not([hidden], [data-unmatched])"))
      })
      this.gridTargets.filter(within).forEach((grid) => this.narrow(grid, (room) => allows("room", [room])))
      this.noneTargets.filter(within).forEach((none) => { none.hidden = fitting > 0 || !day.querySelector("article[data-languages]") })
      found += fitting
    })

    this.tell(Object.values(picks).flat().length, found)
    keep(picks)
  }

  narrow(grid, shows) {
    const rooms = words(grid.dataset.rooms)
    const shown = rooms.filter(shows)
    if (shown.length === rooms.length) grid.style.removeProperty("--agenda-columns")
    else grid.style.setProperty("--agenda-columns", rooms.map((room) => (shown.includes(room) ? "minmax(0, 1fr)" : "minmax(0, 0fr)")).join(" "))
    if (shown.length === 1 && rooms.length > 1) grid.style.setProperty("--agenda-gap", "0px")
    else grid.style.removeProperty("--agenda-gap")
  }

  tell(count, found) {
    this.countTarget.hidden = count === 0
    this.countTarget.textContent = count
    this.clearTarget.disabled = count === 0
    this.showTarget.disabled = found === 0
    this.showTarget.textContent = found === 1 ? this.showTarget.dataset.one : this.showTarget.dataset.other.replace("{count}", found)
  }
}

const words = (list) => list.split(" ").filter(Boolean)

// A browser may refuse storage, as in a private window; the picks then last as long as the page.
function read() {
  try {
    return JSON.parse(localStorage.getItem(STORE)) ?? {}
  } catch {
    return {}
  }
}

function keep(picks) {
  try {
    localStorage.setItem(STORE, JSON.stringify(picks))
  } catch {
    // Nothing to keep them in.
  }
}
