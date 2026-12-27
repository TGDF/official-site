import { Controller } from "@hotwired/stimulus"
import encodeQR from "qr"
import { count } from "../lib/counted"
import { keep, read } from "../lib/kept"

const STORE = "agenda-favorites"
// LINE opens a link carrying this in the phone's own browser instead of its built-in one, which keeps
// favourites of its own (https://developers.line.biz/en/docs/line-login/using-line-url-scheme/).
const EXTERNAL = "openExternalBrowser"
const LINK = /^#favorites=([\d,]+)$/

// Agenda favourites: glue from the stars to the list of the sessions they keep
// (docs/design-system.md#glue-controllers). The kept ones are the `saved` value, in the page and in the
// browser for the next visit; a session among them is `data-favorite`, which `agenda-filter` reads. A link
// carries them to another device in its fragment, which never reaches a server, as text or as a QR code;
// opened there, the page asks before it adds them. Scanning opens a page of its own, so every open page
// follows what another keeps.
export default class AgendaFavoritesController extends Controller {
  static targets = ["star", "row", "day", "empty", "count", "link", "code", "copy", "carry", "incoming"]
  static values = { saved: Array, incoming: Array }

  async connect() {
    this.receive = this.receive.bind(this)
    this.follow = this.follow.bind(this)
    window.addEventListener("hashchange", this.receive)
    window.addEventListener("storage", this.follow)
    this.savedValue = read(STORE, []).filter((id) => this.offers(id))
    this.draw()
    this.settle()

    await Promise.all(["ui-toggle", "ui-dialog"].map((name) => customElements.whenDefined(name)))
    if (!this.element.isConnected) return

    this.draw()
    this.receive()
  }

  disconnect() {
    window.removeEventListener("hashchange", this.receive)
    window.removeEventListener("storage", this.follow)
  }

  // Another page of this browser kept something.
  follow({ key }) {
    if (key !== STORE) return

    this.savedValue = read(STORE, [])
    this.draw()
    this.dispatch("change")
  }

  pick({ currentTarget, detail }) {
    const { session } = currentTarget.dataset
    const others = this.savedValue.filter((id) => id !== session)
    this.save(detail.value ? [...others, session] : others)
  }

  // The list opens with the kept ones only; one taken off since then leaves here.
  settle() {
    this.rowTargets.forEach((row) => { row.hidden = !this.savedValue.includes(row.dataset.session) })
    this.draw()
    if (!this.hasCopyTarget) return

    this.copyTarget.textContent = this.copyTarget.dataset.copy
    this.drawCode()
  }

  async copy() {
    await navigator.clipboard.writeText(this.address)
    this.copyTarget.textContent = this.copyTarget.dataset.copied
  }

  receive() {
    const ids = location.hash.match(LINK)?.[1].split(",") ?? []
    if (ids.length === 0) return

    this.incomingValue = [...new Set(ids)].filter((id) => this.offers(id) && !this.savedValue.includes(id))
    if (this.incomingValue.length === 0) return this.forget("favorites")

    count(this.incomingTarget, this.incomingValue.length)
    this.dispatch("open", { detail: { page: "receive" } })
  }

  accept() {
    this.save([...this.savedValue, ...this.incomingValue])
    this.forget("favorites")
  }

  decline() {
    this.forget()
    this.dispatch("close")
  }

  // The link is answered once: without what it carried, a reload does not ask again.
  forget(page) {
    this.incomingValue = []
    const here = new URL(location.href)
    here.hash = ""
    here.searchParams.delete(EXTERNAL)
    history.replaceState(history.state, "", here)
    if (page) this.dispatch("open", { detail: { page } })
  }

  save(ids) {
    this.savedValue = ids
    keep(STORE, ids)
    this.draw()
    this.dispatch("change")
  }

  draw() {
    const saved = new Set(this.savedValue)
    this.starTargets.forEach((star) => {
      star.pressed = saved.has(star.dataset.session)
      star.closest("article")?.toggleAttribute("data-favorite", saved.has(star.dataset.session))
    })
    this.dayTargets.forEach((day) => {
      const rows = this.rowTargets.filter((row) => day.contains(row))
      const kept = rows.filter((row) => saved.has(row.dataset.session))
      rows.forEach((row) => {
        if (kept.includes(row)) row.hidden = false
        row.toggleAttribute("data-removed", !kept.includes(row))
        row.querySelector("[data-overlap]").hidden = !kept.includes(row) || !kept.some((other) => other !== row && overlaps(row, other))
      })
      day.hidden = rows.every((row) => row.hidden)
    })
    if (!this.hasEmptyTarget) return

    this.emptyTarget.hidden = this.dayTargets.some((day) => !day.hidden)
    this.countTarget.hidden = saved.size === 0
    this.countTarget.textContent = saved.size
    this.carryTarget.disabled = saved.size === 0
    this.linkTarget.textContent = this.address
  }

  // One square of the path per dark module, inside the quiet zone of four a camera needs.
  drawCode() {
    const modules = encodeQR(this.address, "raw", { ecc: "medium", border: 4 })
    const squares = modules.flatMap((row, y) => row.map((dark, x) => (dark ? `M${x} ${y}h1v1h-1z` : "")))
    this.codeTarget.setAttribute("viewBox", `0 0 ${modules.length} ${modules.length}`)
    this.codeTarget.querySelector("path").setAttribute("d", squares.join(""))
  }

  offers(id) {
    return this.rowTargets.some((row) => row.dataset.session === id)
  }

  get address() {
    return `${location.origin}${location.pathname}?${EXTERNAL}=1#favorites=${this.savedValue.join(",")}`
  }
}

const overlaps = (one, other) => one.dataset.startsAt < other.dataset.endsAt && other.dataset.startsAt < one.dataset.endsAt
