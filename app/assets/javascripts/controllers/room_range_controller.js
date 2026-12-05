import { Controller } from "@hotwired/stimulus"

// Keeps a slot's rooms side by side on the slot form's checkbox group: checking a room checks
// every room between the first and last checked ones. The group's parent checkbox checks them
// all. The server checks the same rule.
export default class extends Controller {
  get rooms() {
    return [...this.element.querySelectorAll("ui-checkbox:not([parent])")].map((box) => box.getAttribute("value"))
  }

  fill(event) {
    const { value } = event.detail
    if (value.length <= this.element.value.length) return

    const rooms = this.rooms
    const checked = value.map((room) => rooms.indexOf(room))
    const range = rooms.slice(Math.min(...checked), Math.max(...checked) + 1)
    if (range.length === value.length) return

    event.preventDefault()
    this.element.api.setValue(range)
  }
}
