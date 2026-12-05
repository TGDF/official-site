// The foundation roles markup may use (docs/design-system.md#foundations): roles come from the
// theme, fixed scales and the atom list from config/design_system.json, so the docs, the theme and
// the checks name one set. lib/rubocop/cop/design_system/foundation.rb mirrors this for Ruby.
import { readFileSync } from "node:fs"

const root = new URL("../", import.meta.url)
const theme = readFileSync(new URL("app/assets/stylesheets/theme.css", root), "utf8")
const config = JSON.parse(readFileSync(new URL("config/design_system.json", root), "utf8"))
const declared = (prefix) => new Set([...theme.matchAll(new RegExp(`^\\s*--${prefix}-([a-z-]+?):`, "gm"))].map((m) => m[1]).filter((n) => !n.includes("--")))
const utilities = (prefix) => new Set([...theme.matchAll(new RegExp(`^@utility ${prefix}-([a-z]+)`, "gm"))].map((m) => m[1]))

export const ATOMS = config.atoms.map((name) => `app/components/ui/${name}_component.`)
const ROLES = {
  colour: new Set([...declared("color"), "transparent", "current", "inherit"]),
  type: declared("text"),
  shape: new Set([...declared("radius"), "none", "full"]),
  elevation: new Set([...declared("shadow"), "none"]),
  ease: declared("ease"),
  layer: utilities("z"),
  duration: utilities("duration"),
}
const SCALE = Object.fromEntries(Object.entries(config.scales).map(([k, v]) => [k, new Set(v)]))

const VARIANTS = /^(?:[^:\s]+:)*!?-?/
const SIZE = /^(?:xs|sm|base|lg|[2-9]?xl)$/
const NOT_COLOUR = /^(?:text-(?:left|center|right|justify|start|end|wrap|nowrap|balance|pretty|ellipsis|clip)|bg-(?:none|fixed|local|scroll|cover|contain|auto|center|top|bottom|left|right|no-repeat|repeat\S*|clip-\S+|origin-\S+|linear-\S+|radial\S*|conic\S*|blend-\S+)|border(?:-[xytrblse])?(?:-\d+)?|border-(?:solid|dashed|dotted|double|hidden|none|collapse|separate|spacing-\S+)|ring(?:-\d+)?|ring-inset|ring-offset-\d+|outline(?:-\d+)?|outline-(?:none|hidden|solid|dashed|dotted|double|offset-\d+)|divide-[xy](?:-\d+|-reverse)?|decoration-(?:solid|double|dotted|dashed|wavy|auto|from-font|clone|slice|\d+)|(?:fill|stroke)-(?:none|\d+)|(?:from|via|to)-\d+%)$/
const COLOUR = /^(?:bg|text|border(?:-[xytrblse])?|ring(?:-offset)?|outline|fill|stroke|divide|placeholder|decoration|accent|caret|from|via|to)-(.+)$/
const SPACING = /^(?:p[xytrblse]?|m[xytrblse]?|gap(?:-[xy])?|space-[xy])-(.+)$/
const RULES = [
  [/^text-(.+)$/, (v) => SIZE.test(v) ? `a size; use a type role (${[...ROLES.type].join(", ")})` : null],
  [/^font-(thin|extralight|light|normal|medium|semibold|bold|extrabold|black)$/, (v) => SCALE.weight.has(v) ? null : "emphasis uses `font-medium` or `font-semibold` only"],
  [/^rounded(?:-(?:t|r|b|l|s|e|tl|tr|br|bl|ss|se|es|ee))?(?:-(.+))?$/, (v) => v && ROLES.shape.has(v) ? null : `use a shape role (${[...ROLES.shape].join(", ")})`],
  [/^shadow(?:-(.+))?$/, (v) => v && ROLES.elevation.has(v) ? null : `use an elevation role (${[...ROLES.elevation].join(", ")})`],
  [/^z-(.+)$/, (v) => ROLES.layer.has(v) ? null : `use a layer role (${[...ROLES.layer].join(", ")})`],
  [/^duration-(.+)$/, (v) => ROLES.duration.has(v) ? null : "use `duration-base`"],
  [/^ease-(.+)$/, (v) => ROLES.ease.has(v) ? null : "use `ease-base`"],
  [/^opacity-(.+)$/, (v) => SCALE.opacity.has(v) ? null : "use `opacity-50` for a disabled or carried part"],
  [/^border(?:-[xytrblse])?-(\d+)$/, (v) => SCALE.border.has(v) ? null : "a border is 1px, or 2px for the mark of the item in use"],
  [SPACING, (v) => SCALE.spacing.has(v) ? null : `use a spacing step (${[...SCALE.spacing].slice(0, 11).join(", ")})`],
]

// Why a class is not a foundation role, or null when it is one or is not a look at all.
export function foundationOffense(name) {
  const bare = name.replace(VARIANTS, "")
  if (/\[/.test(bare)) return null
  const [base, alpha] = bare.split("/")
  const colour = COLOUR.exec(base)
  if (colour && !NOT_COLOUR.test(base) && !(base.startsWith("text-") && (ROLES.type.has(colour[1]) || SIZE.test(colour[1])))) {
    if (!ROLES.colour.has(colour[1])) return `\`${name}\` is not a colour role`
    if (alpha) return `\`${name}\` adds an opacity; use a derived role such as \`-hover\``
    return null
  }
  for (const [pattern, check] of RULES) {
    const match = pattern.exec(base)
    if (match) { const why = check(match[1]); return why && `\`${name}\`: ${why}` }
  }
  return null
}
