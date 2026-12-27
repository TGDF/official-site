import { Controller } from "@hotwired/stimulus"
import { count } from "../lib/counted"
import { keep, read } from "../lib/kept"

const STORE = "agenda-picks"

// Glue from the panel's Toggle Groups to every day's slots (docs/design-system.md#glue-controllers).
// A session shows when each kind with picks has one of its own among them; a slot naming no rooms is the whole
// venue's. Another room's slots are hidden, and from lg up its column narrows to nothing through
// --agenda-columns, its gap closing through --agenda-gap. A session of another language or tag is
// `data-unmatched="session"`, set back on a wide screen and hidden on a narrow one; while such a pick narrows
// the list a break is `data-unmatched="break"`, hidden on a narrow screen only. With `only` the favourites narrow it as well, as
// long as there are any. The picks stay in the browser for the next visit.
export default class AgendaFilterController extends Controller {
  static targets = ["day", "grid", "section", "slot", "none", "group", "panel", "count", "clear", "show", "favorites", "only"]
  static values = { only: Boolean }

  async connect() {
    if (!this.hasPanelTarget) return

    await Promise.all(["ui-toggle-group", "ui-dialog"].map((name) => customElements.whenDefined(name)))
    if (!this.element.isConnected) return

    const kept = read(STORE, {})
    this.groupTargets.forEach((group) => {
      const offered = [...group.querySelectorAll("ui-toggle")].map((toggle) => toggle.getAttribute("value"))
      group.value = offered.filter((value) => kept[group.dataset.kind]?.includes(value))
    })
    this.onlyValue = kept.only === true
    this.ready = true
    this.apply()
  }

  // The favourites changed; before the kept picks are back there is nothing to apply.
  refresh() {
    if (this.ready) this.apply()
  }

  // The group's valuechange carries the value it is about to take.
  pick({ currentTarget, detail }) {
    this.apply({ [currentTarget.dataset.kind]: detail.value })
  }

  clear() {
    this.groupTargets.forEach((group) => { group.value = [] })
    this.apply()
  }

  show() {
    this.panelTarget.open = false
    this.reach()
  }

  // Only the favourites, or everything again. A panel over the page leaves, so the change is seen.
  toggleOnly() {
    this.onlyValue = !this.onlyValue
    this.apply()
    if (this.panelTarget.modal) this.panelTarget.open = false
    if (this.onlyValue) this.reach()
  }

  // From the list of favourites to a session in the agenda, showing it again where the picks hide it.
  reveal(event) {
    event.preventDefault()
    const slot = document.getElementById(new URL(event.currentTarget.href).hash.slice(1))
    if (slot.getClientRects().length === 0) {
      this.onlyValue = false
      this.clear()
    }
    if (this.panelTarget.modal) this.panelTarget.open = false
    this.reach(slot)
  }

  // By default to the first session that fits, which may be far below on a wide screen.
  reach(slot = this.slotTargets.find((part) => part.dataset.session && !part.hidden && !("unmatched" in part.dataset))) {
    const section = this.sectionTargets.find((part) => part.contains(slot))
    const target = section?.getClientRects().length > 0 ? section : slot
    target?.scrollIntoView({ behavior: "smooth", block: "start" })
  }

  apply(changed = {}) {
    const picks = { ...Object.fromEntries(this.groupTargets.map((group) => [group.dataset.kind, [...group.value]])), ...changed }
    const allows = (kind, values) => !picks[kind]?.length || values.some((value) => picks[kind].includes(value))
    const only = this.onlyValue && this.slotTargets.some((slot) => "favorite" in slot.dataset)
    this.onlyValue = only
    const narrowed = only || ["language", "tag"].some((kind) => picks[kind]?.length > 0)
    let found = 0

    this.dayTargets.forEach((day) => {
      const within = (part) => day.contains(part)
      let fitting = 0
      this.slotTargets.filter(within).forEach((slot) => {
        const { rooms, languages, tags, session, favorite } = slot.dataset
        slot.hidden = rooms !== undefined && !allows("room", words(rooms))
        const fits = session ? allows("language", words(languages)) && allows("tag", words(tags)) && (!only || favorite !== undefined) : !narrowed
        if (fits) delete slot.dataset.unmatched
        else slot.dataset.unmatched = session ? "session" : "break"
        if (session && fits && !slot.hidden) fitting += 1
      })
      this.sectionTargets.filter(within).forEach((section) => {
        section.hidden = !section.querySelector("article:not([hidden])")
        section.toggleAttribute("data-unmatched", !section.querySelector("article:not([hidden], [data-unmatched])"))
      })
      this.gridTargets.filter(within).forEach((grid) => this.narrow(grid, (room) => allows("room", [room])))
      this.noneTargets.filter(within).forEach((none) => { none.hidden = fitting > 0 || !day.querySelector("article[data-session]") })
      found += fitting
    })

    this.tell(Object.values(picks).flat().length, found)
    keep(STORE, { ...picks, only })
  }

  narrow(grid, shows) {
    const rooms = words(grid.dataset.rooms)
    const shown = rooms.filter(shows)
    if (shown.length === rooms.length) grid.style.removeProperty("--agenda-columns")
    else grid.style.setProperty("--agenda-columns", rooms.map((room) => (shown.includes(room) ? "minmax(0, 1fr)" : "minmax(0, 0fr)")).join(" "))
    if (shown.length === 1 && rooms.length > 1) grid.style.setProperty("--agenda-gap", "0px")
    else grid.style.removeProperty("--agenda-gap")
  }

  tell(picked, found) {
    if (this.hasCountTarget) {
      this.countTarget.hidden = picked === 0
      this.countTarget.textContent = picked
    }
    this.clearTarget.disabled = picked === 0
    this.showTarget.disabled = found === 0
    count(this.showTarget, found)
    if (!this.hasOnlyTarget) return

    this.favoritesTarget.toggleAttribute("data-active", this.onlyValue)
    this.onlyTarget.disabled = !this.slotTargets.some((slot) => "favorite" in slot.dataset)
    this.onlyTarget.textContent = this.onlyValue ? this.onlyTarget.dataset.on : this.onlyTarget.dataset.off
  }
}

const words = (list) => list.split(" ").filter(Boolean)
