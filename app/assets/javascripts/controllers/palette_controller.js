import { Controller } from "@hotwired/stimulus"

// Palette: glue from a year's theme section to its colour pickers (docs/design-system.md#glue-controllers).
// A preset sets every colour, only when the admin asks, so a colour being tuned is never changed under them.
export default class extends Controller {
  static targets = ["color"]
  static values = { presets: Object }

  apply({ params: { preset } }) {
    Object.entries(this.presetsValue[preset]).forEach(([slot, color]) => this.picker(slot)?.api.setValue(color))
  }

  picker(slot) {
    return this.colorTargets.find((color) => color.dataset.paletteSlot === slot)
  }
}
