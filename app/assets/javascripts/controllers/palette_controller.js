import { Controller } from "@hotwired/stimulus"
import { convertColor, parseColor } from "@ui-sdk/core/color"

// How much darker in OKLCH lightness each hover colour sits below the brand, as Tailwind's red-600
// and red-700 sit below red-500.
const HOVERS = { brand_hover: 0.06, link_hover: 0.132 }

// Palette: glue from a year's theme section to its colour pickers (docs/design-system.md#glue-controllers).
// A preset sets every colour, and a brand colour the admin picks suggests the two hover colours.
// Each stays the admin's to change before saving.
export default class extends Controller {
  static targets = ["color"]
  static values = { presets: Object }

  apply({ params: { preset } }) {
    Object.entries(this.presetsValue[preset]).forEach(([slot, color]) => this.picker(slot)?.api.setValue(color))
  }

  // Only the admin's own pick commits, so a preset keeps its own hovers.
  suggest({ detail: { value } }) {
    const [lightness, chroma, hue] = convertColor(parseColor(value), "oklch").coords

    Object.entries(HOVERS).forEach(([slot, step]) => {
      const darker = Math.max(lightness - step, 0).toFixed(3)
      this.picker(slot)?.api.setValue(`oklch(${darker} ${chroma} ${hue ?? "none"})`)
    })
  }

  picker(slot) {
    return this.colorTargets.find((color) => color.dataset.paletteSlot === slot)
  }
}
