import { Controller } from "@hotwired/stimulus"
import { convertColor, parseColor } from "@ui-sdk/core/color"

// How much darker in OKLCH lightness the hover colour sits below the brand, as Tailwind's red-600 sits
// below red-500.
const HOVER_STEP = 0.06

// Palette: glue from a year's theme section to its colour pickers (docs/design-system.md#glue-controllers).
// A preset sets every colour, and a suggestion sets the hover colour from the brand. Both run
// only when the admin asks, so a colour being tuned is never changed under them.
export default class extends Controller {
  static targets = ["color"]
  static values = { presets: Object }

  apply({ params: { preset } }) {
    Object.entries(this.presetsValue[preset]).forEach(([slot, color]) => this.picker(slot)?.api.setValue(color))
  }

  suggest() {
    const [lightness, chroma, hue] = convertColor(parseColor(this.picker("brand").api.getValue()), "oklch").coords

    const darker = Math.max(lightness - HOVER_STEP, 0).toFixed(3)

    this.picker("brand_hover")?.api.setValue(`oklch(${darker} ${chroma} ${hue ?? "none"})`)
  }

  picker(slot) {
    return this.colorTargets.find((color) => color.dataset.paletteSlot === slot)
  }
}
