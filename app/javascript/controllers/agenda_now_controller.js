import { Controller } from "@hotwired/stimulus"

// Agenda now: on the event day, marks what runs at this moment as `aria-current="time"`: each slot,
// start time and row whose data-starts-at and data-ends-at hold the day's wall-clock time in its
// time zone. The slot, strip and text draw that state (docs/design-system.md#state-fragments). It looks
// again every minute, and offers a jump to the running slots while any run.
export default class AgendaNowController extends Controller {
  static targets = ["day", "section", "jump"]

  connect() {
    this.mark()
    this.timer = setInterval(() => this.mark(), 60_000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  mark() {
    let running = false
    this.dayTargets.forEach((day) => {
      const now = wallClock(day.dataset.date, day.dataset.timeZone)
      day.querySelectorAll("[data-starts-at]").forEach((part) => {
        const current = now !== null && part.dataset.startsAt <= now && now < part.dataset.endsAt
        if (current) part.setAttribute("aria-current", "time")
        else part.removeAttribute("aria-current")
        running ||= current
      })
    })
    if (this.hasJumpTarget) this.jumpTarget.hidden = !running
  }

  // To the first running slot on screen; below lg to its start time's section, whose heading sticks
  // above it.
  jump() {
    const slot = [...this.element.querySelectorAll("article[aria-current=time]")].find((part) => part.checkVisibility())
    if (!slot) return

    const section = this.sectionTargets.find((part) => part.contains(slot))
    const target = section?.getClientRects().length > 0 ? section : slot
    target.scrollIntoView({ behavior: "smooth", block: "start" })
  }
}

// The time on `date` in `timeZone` as "HH:MM", or null on any other day.
function wallClock(date, timeZone) {
  const parts = Object.fromEntries(new Intl.DateTimeFormat("en-CA", {
    timeZone, year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", hourCycle: "h23"
  }).formatToParts(new Date()).map(({ type, value }) => [type, value]))
  if (`${parts.year}-${parts.month}-${parts.day}` !== date) return null

  return `${parts.hour}:${parts.minute}`
}
