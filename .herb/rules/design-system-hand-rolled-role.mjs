import { BaseRuleVisitor, ParserRule, getAttributes, getAttributeName } from "@herb-tools/linter"

// Roles whose keyboard pattern an Element or Component must implement (ui-sdk "Don't hand-roll").
const WIDGET_ROLES = new Set(["menu", "menubar", "menuitem", "listbox", "option", "dialog", "alertdialog", "tablist", "tab", "tabpanel", "switch", "slider", "radiogroup", "toolbar", "tree", "treeitem", "combobox"])

class Visitor extends BaseRuleVisitor {
  visitHTMLOpenTagNode(node) {
    for (const attribute of getAttributes(node)) {
      if (getAttributeName(attribute) !== "role") continue
      const role = (attribute.value?.children || []).map((child) => child.content ?? "").join("").trim()
      if (WIDGET_ROLES.has(role))
        this.addOffense(`\`role="${role}"\` belongs inside the Element or Component that implements its keyboard pattern (docs/design-system.md#elements).`, attribute.location)
    }
    super.visitHTMLOpenTagNode(node)
  }
}

export default class DesignSystemHandRolledRole extends ParserRule {
  static ruleName = "design-system-hand-rolled-role"
  check(result, context) { const visitor = new Visitor(this.ruleName, context); visitor.visit(result.value); return visitor.offenses }
}
