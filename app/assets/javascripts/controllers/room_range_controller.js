import { Controller } from "@hotwired/stimulus"

// Keeps a slot's rooms side by side: checking a room checks every room between the first
// and last checked ones, and "all rooms" checks them all. The server checks the same rule.
export default class extends Controller {
  get boxes() {
    return [...this.element.querySelectorAll("input[type=checkbox]")]
  }

  fill(event) {
    if (!event.target.checked) return

    const checked = this.boxes.map((box, index) => (box.checked ? index : null)).filter((index) => index !== null)
    const [first, last] = [Math.min(...checked), Math.max(...checked)]
    this.boxes.forEach((box, index) => { if (index >= first && index <= last) box.checked = true })
  }

  all() {
    this.boxes.forEach((box) => { box.checked = true })
  }
}
