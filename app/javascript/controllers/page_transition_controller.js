import { Controller } from "@hotwired/stimulus"

const ARRIVED = "entering"
const SHARED = "shared"

// Page transition: glue from Turbo's visits to what moves between two pages (docs/design-system.md#page-transitions).
// Turbo runs the browser's view transition; this names the one record both pages show, by `data-shared` on its
// picture and name and on the head of each page, and lets the new page's parts enter one after another, by `data-entering` and --enter-delay.
// It sits on <html>, which Turbo keeps while it replaces the body.
export default class PageTransitionController extends Controller {
  static targets = ["part", "picture", "name", "hold"]

  connect() {
    this.here = location.pathname
    this.scrolls = new Map()
  }

  // The link pressed, since one record may be on the page several times.
  choose({ target }) {
    this.link = target
  }

  // Before the page leaves: the picture of the record it opens, or else the page's own.
  leave({ detail }) {
    this.arriving = false
    this.restores = detail.action === "restore"
    const to = new URL(detail.url).pathname
    const link = this.link && new URL(this.link.href).pathname === to ? this.link : null

    this.scrolls.set(this.here, scrollY)
    this.clear()
    this.hold()
    this.record = [to, this.here].find((record) => this.share(record, link))
    this.enteredAt = null
    this.link = null
  }

  // Turbo renders a visit twice when it has the page cached: the second continues where the first is.
  arrive() {
    this.arriving = true
    this.here = location.pathname
    this.clear()
    if (!this.moves) return

    this.hold()
    this.share(this.record ?? this.here)
    this.enter()
  }

  // A part shown again later, as when the agenda shows another room, does not enter again.
  settle({ target, animationName }) {
    if (animationName === "enter") delete target.dataset[ARRIVED]
  }

  enter() {
    this.enteredAt ??= performance.now()
    const elapsed = Math.round(performance.now() - this.enteredAt)
    const parts = this.partTargets.filter((part) => !this.keepsStill(part)).map((part) => ({ part, box: this.box(part) }))
      .filter(({ box }) => box.width > 0 && this.isInWindow(box))
    const first = Math.min(...parts.map(({ box }) => box.left + box.top))

    parts.forEach(({ part, box }) => {
      const lag = this.returns ? 0 : this.lag(box.left + box.top - first, innerWidth + innerHeight - first)
      part.style.setProperty("--enter-delay", `calc(var(--motion-delay) * ${lag} - ${elapsed}ms)`)
      part.dataset[ARRIVED] = ""
    })
  }

  // How far along the 45-degree slant a part lies, from the first part to the window's far corner. That corner
  // is seldom filled, so the wait is spent before it.
  lag(distance, length) {
    return Math.min((distance / length) * 1.4, 1).toFixed(2)
  }

  // The head of a page stays where it is, unless the reader has scrolled past it.
  hold() {
    this.holdTargets.filter((target) => this.isInWindow(this.box(target))).forEach((target) => { target.dataset[SHARED] = "" })
  }

  // Whether the page shows the record's picture; it goes with the record's name.
  share(record, link) {
    const own = record === this.here
    const isRecords = (target) => (own ? !target.dataset.record : target.dataset.record === record)
    const picture = this.pictureTargets.filter(isRecords)
      .find((target) => (link && !own ? link.closest("article")?.contains(target) : this.isInWindow(this.box(target))))
    if (!picture) return false

    const card = picture.closest("article, section")
    const name = this.nameTargets.find((target) => isRecords(target) && card?.contains(target))
    ;[picture, name].forEach((target) => { if (target) target.dataset[SHARED] = "" })
    return true
  }

  clear() {
    this.element.querySelectorAll(`[data-${ARRIVED}], [data-${SHARED}]`).forEach((target) => {
      delete target.dataset[ARRIVED]
      delete target.dataset[SHARED]
      target.style.removeProperty("--enter-delay")
    })
  }

  // A part holding other parts leaves the movement to them, and one holding what the pages share stays in place.
  keepsStill(part) {
    return this.partTargets.some((target) => target !== part && part.contains(target)) || part.querySelector(`[data-${SHARED}]`) !== null
  }

  isInWindow({ top, height }) {
    return top < innerHeight && top + height > 0
  }

  // Where the window will show it. A page Turbo has just rendered still has the last one's scroll: a new page
  // opens at its top, and one from the history where the reader left it.
  box(target) {
    const { left, top, width, height } = target.getBoundingClientRect()
    const ahead = this.arriving ? scrollY - (this.restores ? this.scrolls.get(this.here) ?? 0 : 0) : 0
    return { left, top: top + ahead, width, height }
  }

  get returns() {
    return this.element.dataset.turboVisitDirection === "back"
  }

  get moves() {
    return document.startViewTransition !== undefined && !matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
