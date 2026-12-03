// Shared matching for the design system rules (docs/design-system.md).
import { getAttributes, getAttributeName } from "@herb-tools/linter"

const HUES = "slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose"
const COLOR_UTILITIES = "bg|text|border(?:-[xytrbl])?|ring|ring-offset|fill|stroke|from|via|to|divide|outline|placeholder|shadow|decoration|accent|caret"
export const PALETTE_CLASS = new RegExp(`^(?:[\\w-]+:)*-?(?:${COLOR_UTILITIES})-(?:white|black|(?:${HUES})-\\d{2,3})(?:/\\d+)?$`)
export const ARBITRARY_CLASS = /\[[^\]]*\]/

// Class lists written in the template: the literal parts of a class attribute, and string
// literals passed as `class:` to a helper in ERB output.
export function eachClassList(node, visit) {
  if (node.type === "AST_HTML_OPEN_TAG_NODE") {
    for (const attribute of getAttributes(node)) {
      if (getAttributeName(attribute) !== "class") continue
      const literal = (attribute.value?.children || []).filter((child) => child.type === "AST_LITERAL_NODE").map((child) => child.content).join(" ")
      visit(literal, attribute.location)
    }
  } else {
    const source = node.content?.value || ""
    for (const match of source.matchAll(/class:\s*(["'])(.*?)\1/g)) visit(match[2], node.location)
  }
}

export const classesIn = (list) => list.split(/\s+/).filter(Boolean)
