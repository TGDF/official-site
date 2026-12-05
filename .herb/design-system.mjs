// Shared matching for the design system rules (docs/design-system.md). The layout list comes from
// config/design_system.json, the file lib/design_system/classifier.rb reads for Ruby.
import { readFileSync } from "node:fs"
import { getAttributes, getAttributeName } from "@herb-tools/linter"

const config = JSON.parse(readFileSync(new URL("../config/design_system.json", import.meta.url), "utf8"))
const LAYOUT = config.classes.layout.map((pattern) => new RegExp(`^(?:${pattern})$`))
const VARIANTS = /^(?:[^:\s]+:)*/

export const isLayout = (name) => {
  const bare = name.replace(VARIANTS, "").replace(/^!|!$/g, "")
  return LAYOUT.some((pattern) => pattern.test(bare))
}

// Class lists written in the template: the literal parts of a class attribute, and string
// literals passed as `class:` to a helper in ERB output, without their interpolations.
export function eachClassList(node, visit) {
  if (node.type === "AST_HTML_OPEN_TAG_NODE") {
    for (const attribute of getAttributes(node)) {
      if (getAttributeName(attribute) !== "class") continue
      const literal = (attribute.value?.children || []).filter((child) => child.type === "AST_LITERAL_NODE").map((child) => child.content).join(" ")
      visit(literal, attribute.location)
    }
  } else {
    const source = node.content?.value || ""
    for (const match of source.matchAll(/class:\s*(["'])(.*?)\1/g)) visit(match[2].replace(/#\{[^}]*\}/g, " "), node.location)
  }
}

export const classesIn = (list) => list.split(/\s+/).filter(Boolean)
