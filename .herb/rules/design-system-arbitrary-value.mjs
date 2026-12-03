import { BaseRuleVisitor, ParserRule } from "@herb-tools/linter"
import { ARBITRARY_CLASS, eachClassList, classesIn } from "../design-system.mjs"

class Visitor extends BaseRuleVisitor {
  check(node) {
    eachClassList(node, (list, location) => {
      for (const name of classesIn(list).filter((c) => ARBITRARY_CLASS.test(c)))
        this.addOffense(`\`${name}\` uses an arbitrary value; use the Tailwind scale or a token (docs/design-system.md#tokens).`, location)
    })
  }
  visitHTMLOpenTagNode(node) { this.check(node); super.visitHTMLOpenTagNode(node) }
  visitERBContentNode(node) { this.check(node); super.visitERBContentNode(node) }
}

export default class DesignSystemArbitraryValue extends ParserRule {
  static ruleName = "design-system-arbitrary-value"
  check(result, context) { const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
