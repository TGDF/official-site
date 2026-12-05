import { BaseRuleVisitor, ParserRule } from "@herb-tools/linter"
import { eachClassList, classesIn } from "../design-system.mjs"
import { foundationOffense } from "../foundation.mjs"

// Every look is a foundation role: colour, type, shape, elevation, layer, motion and spacing come
// from the theme's roles and the fixed scales (docs/design-system.md#foundations).
class Visitor extends BaseRuleVisitor {
  check(node) {
    eachClassList(node, (list, location) => {
      for (const name of classesIn(list)) {
        const why = foundationOffense(name)
        if (why) this.addOffense(`${why} (docs/design-system.md#foundations).`, location)
      }
    })
  }
  visitHTMLOpenTagNode(node) { this.check(node); super.visitHTMLOpenTagNode(node) }
  visitERBContentNode(node) { this.check(node); super.visitERBContentNode(node) }
}

export default class DesignSystemFoundationRole extends ParserRule {
  static ruleName = "design-system-foundation-role"
  check(result, context) { const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
