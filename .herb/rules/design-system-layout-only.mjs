import { BaseRuleVisitor, ParserRule } from "@herb-tools/linter"
import { eachClassList, classesIn, isLayout } from "../design-system.mjs"

// A class written in a template may only arrange: every look is named in config/design_system.json
// and reached through `look(...)` (docs/design-system.md#looks). RuboCop's DesignSystem/LayoutOnly
// checks the same in Ruby.
class Visitor extends BaseRuleVisitor {
  check(node) {
    eachClassList(node, (list, location) => {
      for (const name of classesIn(list).filter((c) => !isLayout(c)))
        this.addOffense(`\`${name}\` is not layout; name the look in config/design_system.json (docs/design-system.md#looks).`, location)
    })
  }
  visitHTMLOpenTagNode(node) { this.check(node); super.visitHTMLOpenTagNode(node) }
  visitERBContentNode(node) { this.check(node); super.visitERBContentNode(node) }
}

export default class DesignSystemLayoutOnly extends ParserRule {
  static ruleName = "design-system-layout-only"
  check(result, context) { const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
