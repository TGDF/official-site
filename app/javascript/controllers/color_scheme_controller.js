import { Controller } from "@hotwired/stimulus"

const KEY = "color-scheme"
const SCHEMES = ["auto", "light", "dark"]

// Colour scheme: glue from the header's button to the colours of the page (docs/design-system.md#colour-schemes).
// It sits on <html>, which Turbo keeps while it replaces the body. shared/_color_scheme reads the choice back
// before a page is drawn; a page left to the system stores nothing.
export default class ColorSchemeController extends Controller {
  next() {
    const { dataset } = this.element
    dataset.colorScheme = SCHEMES[(SCHEMES.indexOf(dataset.colorScheme) + 1) % SCHEMES.length]
    this.remember(dataset.colorScheme)
  }

  // A browser that refuses storage keeps the choice until the page is loaded again.
  remember(scheme) {
    try {
      if (scheme === SCHEMES[0]) localStorage.removeItem(KEY)
      else localStorage.setItem(KEY, scheme)
    } catch {}
  }
}
