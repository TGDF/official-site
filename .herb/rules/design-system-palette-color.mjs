import { BaseRuleVisitor, ParserRule } from "@herb-tools/linter"
import { PALETTE_CLASS, eachClassList, classesIn } from "../design-system.mjs"

class Visitor extends BaseRuleVisitor {
  check(node) {
    eachClassList(node, (list, location) => {
      for (const name of classesIn(list).filter((c) => PALETTE_CLASS.test(c)))
        this.addOffense(`\`${name}\` names a palette colour; use a semantic token (docs/design-system.md#tokens).`, location)
    })
  }
  visitHTMLOpenTagNode(node) { this.check(node); super.visitHTMLOpenTagNode(node) }
  visitERBContentNode(node) { this.check(node); super.visitERBContentNode(node) }
}

export default class DesignSystemPaletteColor extends ParserRule {
  static ruleName = "design-system-palette-color"
  check(result, context) { const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
