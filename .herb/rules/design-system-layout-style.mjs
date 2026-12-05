import { BaseRuleVisitor, ParserRule } from "@herb-tools/linter"
import { eachClassList, classesIn } from "../design-system.mjs"

// A view, a layout or a component outside `Ui::` arranges Elements; type, colour, borders,
// radius, shadow and rich text styles belong to the Element that owns the part
// (docs/design-system.md#layouts). Removing a border a tag draws by default adds no look.
const RESET = /^(?:[\w-]+:)*border-(?:0|none)$/
const STYLE_CLASS = /^(?:[\w-]+:)*(?:text-(?:xs|sm|base|lg|[2-9]?xl)|font-(?:thin|light|normal|medium|semibold|bold|extrabold|black)|text-[a-z]+(?:-[a-z]+)*-?foreground|text-(?:primary|link-hover|destructive)|bg-[a-z-]+|border(?:-.+)?|rounded(?:-.+)?|shadow(?:-.+)?|prose(?:-.+)?|underline|antialiased)$/

class Visitor extends BaseRuleVisitor {
  check(node) {
    eachClassList(node, (list, location) => {
      for (const name of classesIn(list).filter((c) => STYLE_CLASS.test(c) && !RESET.test(c)))
        this.addOffense(`\`${name}\` styles a part outside its Element; render the \`Ui::\` Element that owns it (docs/design-system.md#layouts).`, location)
    })
  }
  visitHTMLOpenTagNode(node) { this.check(node); super.visitHTMLOpenTagNode(node) }
  visitERBContentNode(node) { this.check(node); super.visitERBContentNode(node) }
}

export default class DesignSystemLayoutStyle extends ParserRule {
  static ruleName = "design-system-layout-style"
  check(result, context) { const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
