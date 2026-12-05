import { BaseRuleVisitor, ParserRule } from "@herb-tools/linter"
import { eachClassList, classesIn } from "../design-system.mjs"
import { ATOMS } from "../foundation.mjs"

// Only atoms style parts: a view, a layout or any component but an atom arranges atoms, and type,
// colour, borders, radius, shadow and rich text belong to the atom that owns the part
// (docs/design-system.md#atoms). The atoms are listed in config/design_system.json. Removing a border a tag draws by default adds no look.
const RESET = /^(?:[\w-]+:)*border-(?:0|none)$/
const STYLE_CLASS = /^(?:[\w-]+:)*(?:text-(?:xs|sm|base|lg|[2-9]?xl)|font-(?:thin|light|normal|medium|semibold|bold|extrabold|black)|text-[a-z]+(?:-[a-z]+)*-?foreground|text-(?:primary|primary-hover|destructive)|bg-[a-z-]+|border(?:-.+)?|rounded(?:-.+)?|shadow(?:-.+)?|prose(?:-.+)?|underline|antialiased)$/

class Visitor extends BaseRuleVisitor {
  check(node) {
    eachClassList(node, (list, location) => {
      for (const name of classesIn(list).filter((c) => STYLE_CLASS.test(c) && !RESET.test(c)))
        this.addOffense(`\`${name}\` styles a part outside an atom; render the atom that owns it (docs/design-system.md#atoms).`, location)
    })
  }
  visitHTMLOpenTagNode(node) { this.check(node); super.visitHTMLOpenTagNode(node) }
  visitERBContentNode(node) { this.check(node); super.visitERBContentNode(node) }
}

export default class DesignSystemLayoutStyle extends ParserRule {
  static ruleName = "design-system-layout-style"
  check(result, context) {
    if (ATOMS.some((atom) => context?.fileName?.includes(atom))) return []
    const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
