// Keeps a ui-sdk part whole when a Turbo morph changes the page around it.

// A part writes its state as attributes once it upgrades, such as `role`, `tabindex` or
// `aria-selected`, and the server's markup never carries them. A morph would remove them, and a
// part that loses `tabindex` loses focus with it. So on a part, a morph keeps every attribute it
// would remove, except those the server renders and may take away.
const SERVER = new Set(["class", "style", "hidden", "aria-label"])

document.addEventListener("turbo:before-morph-attribute", (event) => {
  const { attributeName, mutationType } = event.detail
  if (mutationType === "remove" && event.target.hasAttribute("data-slot") && !SERVER.has(attributeName)) event.preventDefault()
})

// A morph moves a part to another parent, such as a session from the unscheduled ones into a
// slot. The part lets go of its attributes on the way out and writes them again once placed, and
// with `tabindex` gone it loses focus. A custom element that blurs because it can no longer take
// focus was moved, not left, so focus returns once it can take it again.
document.addEventListener("focusout", ({ target }) => {
  if (!(target instanceof Element) || !target.localName.includes("-") || (target.isConnected && target.hasAttribute("tabindex"))) return
  requestAnimationFrame(() => {
    if (target.isConnected && target.hasAttribute("tabindex") && document.activeElement === document.body) target.focus({ preventScroll: true })
  })
}, true)
