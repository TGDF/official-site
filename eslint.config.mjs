// Scripts change how a part looks only through its attributes (docs/design-system.md#behaviour).
// An inline style may carry a CSS custom property, a value no class can name, which a class
// then reads; any other style written from a script hides a look from the design system's checks.
const STYLE = "Set a state attribute or a CSS custom property (`style.setProperty(\"--name\", value)`) that a class reads, not an inline style."

export default [
  { ignores: ["app/assets/builds/", "coverage/", "public/", "tmp/", "vendor/"] },
  {
    files: ["app/javascript/**/*.js", "app/assets/javascripts/**/*.js"],
    rules: {
      "no-restricted-syntax": [
        "error",
        { selector: "AssignmentExpression > MemberExpression.left[object.property.name='style']", message: STYLE },
        { selector: "AssignmentExpression > MemberExpression.left[property.name='style']", message: STYLE },
        { selector: "CallExpression[callee.object.property.name='style'][callee.property.name='setProperty']:not([arguments.0.value=/^--/])", message: STYLE },
        { selector: "CallExpression[callee.property.name='setAttribute'][arguments.0.value='style']", message: STYLE },
        { selector: "CallExpression[callee.object.name='Object'][callee.property.name='assign'][arguments.0.property.name='style']", message: STYLE }
      ]
    }
  }
]
