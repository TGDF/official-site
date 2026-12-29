# Design System

The front site and the admin share one design system: one token vocabulary, one registry of looks and one set of components. No component belongs to a site. Where the sites must differ, a palette gives a different colour or cut.

| Site part | Shells | Theme |
|---|---|---|
| Front | `application`, `preview` | `front` |
| Admin | `admin`, `admin_login` | `admin` |

## Two Axes

Every part sits on two axes. The behaviour axis follows [ui-sdk](https://ui-sdk.dev/docs/core) and sorts parts by what a person does with them. The visual axis follows [Atomic Design](https://atomicdesign.bradfrost.com/chapter-2/) and sorts parts by what they are made of.

| Axis | Asks | Decides |
|---|---|---|
| Behaviour | What does the person do with it? | Who drives it: native element, ui-sdk part, Stimulus |
| Visual | What is it made of? | Its level, and whether it may name a look |

The two axes meet in one part. A ui-sdk part, such as a button, is drawn by one atom. A ui-sdk component made of parts, such as a dialog, is drawn by a molecule or an organism with the same parts.

## Visual Levels

Each level is built only from the levels below it. A Tailwind utility is the lowest level, and only the atoms name looks; everything above them is composition.

```
┌──────────────┐
│ View (a)     │
└──────┬───────┘
       │ fills
┌──────▼───────┐
│ Template     │
└──────┬───────┘
       │ places
┌──────▼───────┐
│ Composite (b)│
└──────┬───────┘
       │ composes
┌──────▼───────┐
│ Atom         │
└──────┬───────┘
       │ names
┌──────▼───────┐
│ Look (c)     │
└──────┬───────┘
       │ writes
┌──────▼───────┐
│ Token (d)    │
└──────┬───────┘
       │ makes
┌──────▼───────┐
│ Utility      │
└──────────────┘
```

- (a) A view in `app/views`, inside a shell from `app/views/layouts`.
- (b) A molecule, a recipe or an organism.
- (c) A named entry of the registry, `config/design_system.json`.
- (d) A variable named in `app/assets/stylesheets/theme.css`.

ViewComponent spans the atom, the composites and the template; only views and layouts sit outside it.

### Level Rules

Each level writes one kind of thing, so every look has one owner.

| Level | Holds | Writes |
|---|---|---|
| Token | A named design value | A CSS variable |
| Atom | One part with its states | Its look, by name from the registry |
| Molecule | Atoms forming one unit, such as a field | Layout and placement entries |
| Recipe | An existing part filled with one kind of data, such as a ticket in a `Card` | Nothing of its own |
| Organism | A section of molecules, such as a sidebar | Layout and placement entries |
| Template | A kind of page, with its spacing | Layout and placement entries |
| View | One page, filling a template with data | Layout classes only |

### Placement

A level is recorded in the catalogue and in its preview's notes, not in a folder name.

| Part | Location | Name |
|---|---|---|
| Atom, molecule, organism for any record | `app/components/ui/` | `Ui::<Name>Component` |
| Molecule, recipe or organism for one domain | `app/components/<domain>/`, `app/components/` | `Agenda::SlotComponent` |
| Template | `app/components/templates/` | `Templates::<Kind>Component` |
| Shell | `app/views/layouts/` | `admin`, `application` |
| View | `app/views/` | `admin/news/index` |

## Tokens

A token names a design value, and `theme.css` holds only tokens: `@theme inline` variables and the scopes that set them, as shadcn/ui does ([theming](https://ui.shadcn.com/docs/theming)). Tailwind turns each token into utilities, such as `bg-muted` or `gap-4`.

```
┌─────────────┐ picked by ┌────────────────┐ read by ┌───────────┐ makes ┌─────────────┐
│ Palette (a) │──────────▶│ Theme slot (b) │────────▶│ Token     │──────▶│ Utility     │
└─────────────┘           └────────────────┘         └───────────┘       └─────────────┘
```

- (a) Tailwind's scales, and its colours or a hex of our own.
- (b) `--theme-*`, for a value that a palette or a tone changes. A fixed token, such as `--spacing-4`, has one value and no slot.

`@theme inline` resolves a slot where its utility is used, so one build serves both themes ([Tailwind theme variables](https://tailwindcss.com/docs/theme)). `DesignSystem::StylesheetTest` keeps the file to tokens, their scopes, `@layer base`, the utilities below and the `::view-transition` parts, which no class can name.

### Token Groups

Each group is a Tailwind namespace, so its tokens make that namespace's utilities.

| Group | Namespace | Example |
|---|---|---|
| Colour | `--color-*` | `bg-primary`, `text-muted-foreground` |
| Type | `--text-*`, `--font-*`, `--font-weight-*` | `text-heading-md`, `font-semibold` |
| Spacing | `--spacing-*` | `gap-2`, `px-4`, `h-control-md` |
| Width | `--container-*` | `max-w-lg` |
| Shape | `--border-width-*`, `--cut-*` | `border-thin`, `cut-sm` |
| Elevation | `--shadow-*`, `--z-index-*` | `shadow-floating`, `z-overlay` |
| State | `--opacity-*`, `--outline-*` | `opacity-inactive`, `outline-offset-1` |
| Motion | `--ease-*`, `--animate-*`, `@utility duration-base` | `ease-base duration-base`, `animate-enter` |

`prose-theme` is a utility without a namespace: it points the typography plugin's colours at the theme slots.

### Colour Roles

Each colour role has one use, with a `-foreground` pair for the text on it, following [shadcn/ui theming](https://ui.shadcn.com/docs/theming).

| Role | Use |
|---|---|
| `background`, `foreground` | The page, every panel on it, their text and the focus outline |
| `primary` | The main action: the year's dark colour on the front, black in the admin in every year |
| `secondary` | The year's bright colour, under dark text: a small mark, what runs now, an action on the brand |
| `link` | A link: the year's dark colour on the front, the text's own in the admin |
| `muted`, `track` | A quiet or hovered surface, and a recessed one |
| `selected` | The current or selected item and its text: the bright colour on the front, the dark one in the admin |
| `border` | A rule, or the edge of a panel |
| `accent` | The edge of a card on its plate: a rule on a light page, the year's bright colour on a dark one |
| `input` | The edge of a control, which must show at 3:1 against the page |
| `destructive`, `success`, `warning`, `info` | Status |
| `scrim` | The shade behind a dialog |

The brand is no role of its own: it is the slot `--theme-brand`, which the front's `primary` and `link` and the admin's `selected` read, and an `inverse` tone paints as the ground.

A state is the role with its suffix, as `primary-hover` or `muted-hover`, and `primary-hover-foreground` is the text on it, since a dark button turns bright. Markup never adds an opacity modifier such as `/90`. A panel stands out by its edge, and greys are neutral, so no year's colours clash with them.

### Text Sizes

Seven sizes name what the text is, and the region decides how large that is. `data-density="compact"` marks a region where a person works through many small parts: the whole admin, and an agenda day. Every other region is `comfortable`, set for reading; a part inside a compact one takes that size back with `data-density="comfortable"`, as a session for the whole venue does.

| Token | Names | Comfortable | Compact |
|---|---|---|---|
| `display` | A front page, at its top | 60px / 72px | The same |
| `display-sm` | A figure standing alone, such as a price | 44px / 52px | The same |
| `heading-lg` | The page | 36px / 44px | 28px / 36px |
| `heading-md` | A part of the page | 28px / 36px | 20px / 28px |
| `heading-sm` | One record in a list | 20px / 28px | 16px / 24px |
| `body` | Text | 16px / 24px | 16px / 24px |
| `body-sm` | A label, hint or badge | 14px / 20px | 14px / 20px |

On a phone both display sizes are 36px / 44px, and headings take their compact sizes in every region.

The typeface is IBM Plex Sans TC at two weights, `regular` 400 and `semibold` 600. Headings, labels and buttons are semibold. `plex.css` declares it and jsDelivr serves the files, so each shell links both.

### Steps

Spacing and sizes share one scale, numbered in Tailwind's units of 4px. A value that fits no step moves onto one. A step is added only where a design needs a distance the scale skips, and it is a multiple of 8px.

| Step | Size | Usually |
|---|---|---|
| `px` | 1px | A one-pixel edge |
| `1`, `2` | 4px, 8px | Between lines inside a part; between an icon and its text |
| `3`, `4` | 12px, 16px | Inside a control; between parts of a molecule |
| `6`, `8` | 24px, 32px | Between molecules; between regions of a page |
| `12` | 48px | Between records whose parts hang over their edges |
| `16` | 64px | Between sections of a front page |
| `24` | 96px | Between rows of pictures whose columns are shifted, and above the footer on a phone |
| `32` | 128px | A size, such as a room's narrowest column |

A wider box takes Tailwind's container widths `3xs`, `2xs`, `sm`, `md` and `lg`, 256px to 512px, and a share of its row is a fraction, such as `w-1/3`. `--spacing-gutter` is the edge of the page: 24px in the admin, and on the front 16px on a phone, 32px from `md`, 64px from `xl` and 96px from 1440px, growing past that to keep the content within 1536px. Embeds are the exception: the site inside sets the least height, so `Ui::EmbedComponent` holds it.

### Token Names

A token's name is a combination its namespace allows. The registry file's `tokens` lists the words and the combinations, so a new role brings its suffixes and an unlisted word is refused.

| Namespace | Combination | Example |
|---|---|---|
| Colour | role, role-`foreground`, role-`hover`, role-`hover`-`foreground` | `primary-hover` |
| Text | category, category-size | `heading-lg` |
| Font weight | A weight | `semibold` |
| Border and outline width | A thickness | `thin` |
| Outline offset | A step | `1` |
| Cut | A size | `sm` |
| Shadow | A level | `floating` |
| Spacing | A step, the page's edge, a scaled part and its size, a bar and its `height` or `width` | `4`, `gutter`, `control-md`, `topbar-height` |
| Container | A width | `3xs` |

A value gets a name of its own when changing it must change other parts too, even if it equals another today: `gutter` is not `4`, `control-md` keeps a button and an input in line, and `selected-foreground` is not `primary-hover`. A size only one part has needs none: its slot in the registry names it, so the slot takes a step. Ask this before merging or removing a name, since the check sees how a name is written, not what it decides.

A token that nothing uses is refused too. So is one that makes Tailwind reread a layout class: `--spacing-block` would turn `inline-block` into a size.

### Shapes

The front cuts corners and slants labels at 45 degrees; the admin keeps every part square, so its cuts are 0. A part names the cut and its theme gives the size. Tailwind has no utility for these shapes, so `theme.css` adds them.

| Utility | Draws | Front size |
|---|---|---|
| `cut-sm` with `cut-fill-*` | A fill without its top left and bottom right corners | 12px |
| `cut-br-sm` with `cut-fill-*` | The bar naming a picture, without its bottom right corner | 12px |
| `cut-bl-lg` with `cut-fill-*` | The ticket plans' ground, without its bottom left corner | 64px |
| `cut-tl-md`, `cut-tl-lg` | A picture without its top left corner | 32px, 64px |
| `corner-tl-*` | The bright mark in that corner, on the picture's frame, and the page's ground up to the cut | 0.64 of the cut |
| `corner-br-*` | The mark in a quiet surface's corner | 16px, grown to 32px |
| `ribbon-*` with `ribbon-corner-*` | A slanted band, its mark and the page's ground between them, 8px taller than its lines | — |
| `slant-band-*`, `slant-picture-*` in a `slant-frame` | The key visual behind its bright band, hanging from the top edge or standing on the bottom one; `slant-band-full-*` runs between both | As steep as its frame is high |
| `slide-crop-top`, `slide-crop-bottom` | The part of a slide the key visual shows | — |
| `reversed` | A logo drawn for white paper, in greys and light on a dark ground | — |
| `hatch` | Diagonal stripes in the `border` colour | 4px in 12px |

A fill is a gradient, not a clipped box, so a focus outline stays whole.

### Motion

Motion shows what answers the pointer and where a part came from. A movement takes 150ms on one curve, which the fragment `@motion` sets; one that covers the screen takes 300ms with `duration-slow`, as its edge has further to go. Tailwind has no namespace for durations, so both read a `--motion-duration*` variable, `0ms` under `prefers-reduced-motion`.

| Movement | Utility | Used by |
|---|---|---|
| A colour fades | `transition-colors` | A link, a quiet button, a menu entry |
| An underline thickens | `decoration-thick` | A link inside a sentence, rich text included, as a dark year's colour is near the text's own |
| A bright fill crosses along the 45-degree slant | `sweep-*` with `sweep-full` | The primary button, the bar naming a speaker or a game |
| A corner's mark grows and turns to the primary colour | `corner-size-*` | A quiet surface holding a record |
| A line draws itself under a label or a logo | `sweep-line-*` with `sweep-full` | An entry of the front's header, a partner's logo |
| The checked fill slides to the option picked | `transition-all` | A segmented control |
| A part fades, or slides as it fades | `@fade`, `@slide_down`, `@slide_up`, `@slide_left` | A backdrop, menu, dialog and toast |
| A part rises 16px into its place as its page opens | `@enter` | A record in a list, a section of a front page |
| A part is uncovered along the 45-degree slant, behind a bright band | `wipe-*` with `wipe-full` | The front's menu on a phone |

A cut fill is a gradient, so `transition-fill` moves its colour and its sweep through registered properties. The admin's `--theme-sweep` starts the sweep across the whole part, so there the same button only fades. A record answers as a whole: its title is a `stretched` link over the record, and the part holding that title reacts through the `record-hover` variant, under the pointer and the keyboard alike. A link inside it stays above the title's and answers too, while the record keeps its own answer. A game's text has several links, so its title covers only its picture and name. What opens moves on the frames ui-sdk marks with `data-starting-style` and `data-ending-style`, and ui-sdk waits for the last before hiding the part.

### Page Transitions

From one front page to the next, what both pages show stays or moves, and the rest gives way. Turbo runs the browser's [view transition](https://turbo.hotwired.dev/handbook/drive#view-transitions), which the front shell turns on; the admin does not. A browser without it, and a reader who asks for less motion, change pages at once.

| Part | From the old page to the new | Marked as |
|---|---|---|
| Header | Stays | `view-transition-header` |
| Head of the page and the `Callout` on it | Stays while in the window, its text fading over | `hold` |
| Picture and name of the record opened | Move to their place on its page, and back | `picture`, `name` |
| Records and sections | Enter one after another along the 45-degree slant; together on the way back | `part` |
| Everything else | Fades in 150ms | — |

A mark is a target of the page transition glue, which sets `data-shared` on what the pages share and `data-entering` on what enters. A `picture` and a `name` in a list carry their record's path in `data-record`; on the record's own page they carry none. A part holding other parts leaves the movement to them. The last part waits `--motion-delay`, 200ms, so a page is at rest within half a second. In a grid, `stagger` shifts columns; the wait between parts is a delay.

### Surfaces

A part rests on the page on a `Surface`, picked by its `variant:`, or floats over it on the registry's `overlay`, picked by its `level:`. shadcn/ui and Material 3 likewise treat surfaces as roles that components apply.

| Panel | Look | Fill, elevation |
|---|---|---|
| Panel on the page, record card | `surface` `outline` | `background`, a `border` edge |
| Menu, popover, carried copy | `overlay` `floating` | `background`, `shadow-floating` |
| Dialog | `overlay` `floating` | `background`, `shadow-floating` |
| Dialog backdrop | `overlay` `scrim` | `scrim`, flat |
| A page's title over its slides | `surface` `brand` | The year's dark colour without its bottom right corner, on a bright plate shifted by 32px and 16px, each a layer of its own so neither shows at the other's edge |
| Ticket card | `surface` `offset` | `background`, an `accent` edge, on a plate shifted by 16px, 8px on a phone so it stays off the screen's edge (`shadow-offset`) |
| Alert | `surface` `status` | `muted` in its tone's tint, a `border` edge |
| The call for proposals' form | `surface` `offset_accent` | As `offset`, on the year's bright plate (`shadow-accent`) |
| Topbar | `topbar` | The brand, flat |
| Sidebar | `sidebar` `frame` | `background`, flat |
| Admin page and sign-in ground | `shell` | `muted`, flat; its panels stand out as `background` |
| Session, news, partner, game | `surface` `muted` | `muted`, flat, its corner marked on the front |
| Ticket plans | `strip` `muted` | `muted`, flat, without its bottom left corner |
| Site header, hero and footer | `navigation`, `hero`, `footer` | The year's dark colour, flat, as an `inverse` region |
| The bar naming a picture | `strip` `brand` | The brand, flat, without its corner |
| Segment track | `segment` `default` | `track`, flat; dark enough for the white checked option to stand out |
| Segment track of a front filter | `segment` `primary` | `muted`, flat; the checked option is `primary` with cut corners |

Every surface is square and takes one padding on all sides, `xs` to `xl`. A strip crosses the page, so its `size:` is only the space above and below; its content keeps its own space at the sides. A ground only one part has, such as the sidebar's, is written in that part's entry.

### Size

A control's height and an icon's box come from fixed size tokens, so controls side by side line up.

| Size | Control height | Icon box |
|---|---|---|
| `sm` | `h-control-sm`, 2rem | `size-icon-sm`, 0.75rem |
| `md` | `h-control-md`, 2.5rem | `size-icon-md`, 1rem |
| `lg` | `h-control-lg`, 3rem | `size-icon-lg`, 1.25rem |

Icons are [Lucide](https://lucide.dev/icons) outlines drawn as inline SVG in the text's colour. `md` goes beside text, `lg` where the icon stands alone or names a status, and `sm` inside a checkbox. Lucide has no brand logos.

A content width comes from a `--container-*` token or the page's edges.

The `container` look holds the page's edges: the site header, the hero, the footer and every section refer to it, so they line up at every width. Its `px-gutter` is a look, so a view cannot write it, and no other entry may at every width. A band's ground may run the full width; what stands on it keeps the edges.

### Image

An image's box comes from its variant in `ImageVariants`, so every size an image is shown at has a name there. A picture takes one of four ratios, with both sides a multiple of 8.

| Ratio | Pictures | Sizes |
|---|---|---|
| 1:1 | Speaker | 384×384 |
| 16:9 | News, game, site figure | 1920×1080, 1024×576, 640×360 |
| 2:1 | Slider | 1920×960; 384×192, 128×64 in the admin |
| 9:4 | Partner logo, fitted whole on `background`, `reversed` on a dark page | 288×128 |

An earlier year's slides stay off the ratios, because its key visuals are drawn at 1920×850. The site's `slider_two_to_one` option chooses 2:1, and `Site#slider_variant` gives the front and the admin the same crop.

## Themes

A theme is a palette: the four colours a year may change. A year is a dark colour, `brand`, and a bright one, `secondary`. The admin is one more palette: it takes the year's two colours for its bar and the current item, and keeps its own black for actions and links.

```css
[data-theme="front"] { --theme-brand: #262626; --theme-secondary: #ffc340; }
[data-theme="admin"] { --theme-brand: #262626; }
```

`[data-theme]` sets every other slot once for both, and the admin replaces those that keep it plain. Each shell sets `data-theme` on `<body>`, and `@layer base` paints that body with `bg-background font-body text-foreground`. A layout sets no colour of its own.

### Colour Schemes

The front has a light and a dark set of colours, and follows the system until the reader picks one. The button in the header turns from auto to light, to dark and back. The admin is always light.

| `data-color-scheme` on `<html>` | Colours |
|---|---|
| `auto` | The system's, as it changes |
| `light`, `dark` | The one picked, kept in this browser for this year's site |
| None, as in the admin | Light |

The `dark` variant in `theme.css` covers both ways to a dark page, and each slot's dark value is written in it once. A year picks no dark colours, since they derive from its own.

| Slot | On a dark page |
|---|---|
| `primary`, `link` | The brand's hue, light, under dark text; near white for a brand without colour |
| An `inverse` region's `background` | The brand's hue, dark |
| `accent` | The bright colour, never darker than a set lightness |
| The bar naming a picture | `inverse` `muted-hover`, since its ground would sink into the card under it |
| Greys, status | Values of their own; a quiet surface is lighter than the page |

A browser that cannot derive a colour from another stays light, and so does paper. A part follows its tokens, so a look names `dark:` only for what no token reaches, such as a picture.

### Tone Scope

A `data-tone` gives one region its own colours, so every atom in it keeps its default look.

| Tone | Slot | Inside the scope |
|---|---|---|
| `inverse` | `background` | The brand |
| `inverse` | `foreground`, `muted-foreground`, `border`, `input`, `link` | The brand's foreground |
| `inverse` | `primary`, `primary-hover` | The secondary colour; the brand's foreground |
| `inverse` | `muted` | The brand with 8% of its foreground |
| `inverse` | `muted-hover` | The brand with 15% of its foreground, so it shows in every year |
| `destructive`, `success`, `warning`, `info` | `muted`, `muted-foreground` | A tint of the page and a shade of the text in the status, `--theme-tint` strong |
| `default` | Every slot above | The page's own again |

The `Strip` atom and the `Topbar` set `inverse`, so a primary button on the strip turns bright and rich text follows through `prose-theme`. The `Alert` sets its status, so its frame is the same for each. A `Menu`'s panel floats over the page, so it is `default` even when its trigger sits on the bar.

### Site Palette

Each year may set four slots of its own in the admin's 佈景 section, so its colours follow its key visual. `<body>` carries them on both sites as an inline style, which outranks the theme and reaches every slot derived from them.

| Site option | Slot |
|---|---|
| `theme_brand` | `--theme-brand` |
| `theme_on_brand` | `--theme-on-brand` |
| `theme_secondary`, `theme_secondary_foreground` | `--theme-secondary`, `--theme-secondary-foreground` |

A colour is a hex, the only form the site accepts, so a value cannot carry other CSS. `config/theme_presets.yml` names whole palettes an admin applies at once. Its `default` is the front theme, a black and a yellow no year owns, so a year still to choose its colours is plain to see. Every year stores its colours, and a new one takes the default on its first options save. A later default so leaves past years as they were shown.

## Looks

A look is the classes of one part, named in the registry `config/design_system.json`. Nothing else writes a look: a component asks for it by name, and the registry builds it from tokens.

```
┌───────────┐ asks ┌────────────┐ loads ┌──────────────┐
│ look(...) │─────▶│ Engine (b) │──────▶│ Registry (a) │
└───────────┘      └─────┬──────┘       └──────────────┘
                         │ reads
                   ┌─────▼──────┐
                   │ theme.css  │
                   └────────────┘
```

- (a) `config/design_system.json`: `classes`, `fragments` and `looks`.
- (b) `lib/design_system/`, Rails-free, so RuboCop loads it too.

| Section | Holds |
|---|---|
| `classes` | What a caller may write: `layout` patterns, look `keywords`, `vendor` classes |
| `fragments` | Shared state classes, expanded by `@name` |
| `looks` | Every named entry: atoms, composites, templates, shells |

### Registry Entries

An entry has a root slot and named slots. Each axis adds classes to the root, or to each slot it names.

```json
"button": {
  "base": "items-center gap-button-gap @focus @disabled",
  "slots": { "form": "inline-block" },
  "variants": { "size": { "sm": "h-control-sm px-3" }, "tone": { "default": null } },
  "defaults": { "size": "md" },
  "required": ["variant"],
  "compound": [{ "when": { "variant": "ghost", "tone": "destructive" }, "class": "text-destructive" }]
}
```

A part may be a string, or a list mixing strings and references such as `{ "ref": "surface", "variant": "muted" }`. A slot then reuses another entry and adds to it. A compound rule colours one combination of axes, as a button's colour follows both how prominent it is and its tone.

### Entry Kinds

An atom's entry holds its look: colour, type, shape and state. Every entry above it is placement: layout classes, spacing tokens and references to atom entries by name.

| Kind | Entries | Asked by |
|---|---|---|
| Atom look | `button`, `surface`, `text`, `heading` | The atom |
| Arrangement | `stack`, `row`, `grid`, `container` | Any level above atoms |
| Composite placement | `sidebar`, `dialog`, `agenda_panel`, `agenda_editor` | Its composite |
| Page placement | `landing`, `article`, `profile`, `form_page`, `sign_in_page` | Its template |
| Shell placement | `shell` | A layout |

A breakpoint never comes as an argument. A named entry carries its own responsive classes, such as `article`'s `lg:flex-row`. Translations such as `-translate-y-1/2` are written only in the registry.

### State Fragments

A fragment draws one state from an attribute, so every part shows it the same way. An entry expands it with `@name`.

| Fragment | State | Set by |
|---|---|---|
| `focus`, `disabled`, `invalid` | Keyboard focus; unavailable; failed validation | `:focus-visible`, `disabled` or `data-disabled`, `aria-invalid` |
| `motion` | The time and curve of every movement | — |
| `fade`, `slide_down`, `slide_up`, `slide_left` | Opening or closing | `data-starting-style`, `data-ending-style` |
| `enter` | Coming in with its page | `data-entering`, `--enter-delay` |
| `hover`, `quiet` | Under the pointer | `:hover` |
| `highlighted`, `selected` | Under keys in a list; chosen | `data-highlighted`, `aria-selected` |
| `current` | The current page or item | `aria-current` |
| `carried`, `moved` | Carried to another list; following the pointer | `data-dragging`, `data-drag-preview`, `data-resizing` |
| `reordered`, `resized` | Moved along its row; sized by the drag | `--drag-x`, `--resize-*` |
| `drop_target`, `empty` | Where a drop lands; nothing in it yet | `data-active`, `data-empty` |
| `current_time` | Running now | `aria-current="time"` |
| `unmatched` | Not what the visitor picked: hidden in a list below `lg`, a session set back in the grid above | `data-unmatched` |

Running now turns a strip and a ribbon to the secondary colour, tones text primary, and gives a surface the page's ground inside a primary outline, where a badge takes the quiet ground. The outline marks it in every year's colours; a tint of the secondary colour would sit too close to the ribbon's. What a person may do with a part belongs to the feature that offers it, so `agenda_editor` expands the fragments of its own parts. A collapsed region is `hidden` or `inert`, so the keyboard skips it.

### Look Helper

`LooksHelper#look` asks the registry for an entry's slot at the chosen axes. A caller adds its own classes through `class:`, and those may only be layout.

```erb
<div class="<%= look(:stack, gap: 6) %>">
<%= tag.div(class: look(:surface, variant: :muted, padding: :md, class: "hidden lg:block")) %>
```

| Argument | Takes |
|---|---|
| `name`, `slot` | An entry, and one of its slots; `:root` by default |
| `**axes` | One value per axis, a list for a `multiple` axis |
| `class:` | Layout classes, or a value `look(...)` returned |

`look` returns `DesignSystem::Classes`. A caller may pass that value on unchanged as another look's `class:`. A placement drawn from the registry is not a look written by hand. An unknown entry, slot, axis or value raises.

### Class Kinds

`DesignSystem::Classifier` sorts every class by what may write it. Variants such as `lg:` and `hover:` are stripped first.

| Kind | Example | Written in |
|---|---|---|
| Layout | `flex`, `hidden`, `col-(--column)`, `m-auto` | Anywhere |
| Token | `bg-muted`, `gap-4`, `border-thin` | The registry |
| Look keyword | `truncate`, `border-dashed`, `-translate-y-1/2` | The registry |
| Vendor | `prose` | The registry |
| Raw | `bg-blue-600`, `w-[20px]`, `p-5` | Nowhere |

Layout arranges without a value: display, position, flex and grid, sizing keywords, text alignment and wrapping, interactivity and accessibility. A margin other than `m-auto` or `m-0` is placement, so it comes from an entry.

### Registry Loading

The registry loads once per code reload. It validates every string in every entry before a page renders.

1. Read the tokens from `theme.css` and the entries from `config/design_system.json`.
2. Refuse any class that is neither a token, a look keyword, a vendor class nor layout.
3. Refuse any layout class a token also makes.
4. Build every slot of every entry, refusing unknown axes and values.

`config/initializers/design_system.rb` resets the registry in `to_prepare`. `config/application.rb` adds both files to `watchable_files`, so an edit reloads like code. In development and test the registry is strict: a non-layout `class:` raises. Elsewhere it passes, so a page never fails over a class.

## Atoms

An atom renders one part: a button, a badge, an input. It owns that part's look in every state, by naming its registry entry, and it is neutral to the site.

| Rule | Reason |
|---|---|
| Takes no slots; a frame atom may render an `Icon` or a `Heading` | Its parts are fixed |
| Asks its own entry for every look | A theme or the registry changes it |
| Styles states from attributes: `aria-*`, `data-*`, `disabled` | State and look never disagree |
| Names every control: visible label or `aria-label` | Assistive technology can announce it |

States use Tailwind's attribute variants, such as `aria-selected:` and `data-open:`. A state Tailwind has no variant for gets a `@custom-variant` in `theme.css`, as `aria-current` does.

### Variant Axes

Each argument that picks a look is one axis of the atom's entry, and the atom passes it to `look` unchanged.

```ruby
look(:button, variant: @variant, tone: @tone, size: @size, class: @html[:class])
```

An axis describes one aspect of the part itself, and the same aspect has the same name on every part.

| Axis | Says | Values |
|---|---|---|
| `tone` | Its colour; `inherit` keeps that of the text it is in | `primary`, `muted`, `destructive` |
| `variant` | How prominent it is, or how it is drawn | `primary`, `outline`, `ghost`; `solid`, `dashed`, `hatch` |
| `size`, `padding` | A step of one scale | `sm`, `md`, `lg` |
| `weight`, `underline`, `width`, `cut` | That property | `strong`, `quiet`, `full`, `md` |

Every value of an axis sets the same properties on one scale; one that does not is brought onto the scale. A value never names a use or a site. A state is an attribute, never a value. Where a part sits, aligns, wraps or hides is layout its caller adds.

### Atom Box

A part's box comes from its content or its arguments, so it looks the same in any container.

| Part | Owns | Leaves to its parent |
|---|---|---|
| Atom | Display, size, inner padding | Where it sits |
| Frame atom | Gap between children, its padding, overflow | Where it sits |
| Image | Width and height of its variant | Scaling down in a narrow container |

A frame atom, such as a surface, wraps the content it is given and spaces it with `gap`. A caller places a part through `class:`, with layout or with a placement entry it asked the registry for.

## Composites

A molecule forms one unit from atoms, and an organism forms a section from molecules. Neither names a look: both arrange the parts below them with layout classes and placement entries.

| Rule | Reason |
|---|---|
| Takes parts through slots, not HTML arguments | Rails escapes slot content ([ViewComponent](https://viewcomponent.org/best_practices.html)) |
| Arranges through `stack`, `row`, `grid` or its own entry | Every look has one owner, the atom |
| A molecule is shared by both sites | One concept is drawn one way |
| An organism may differ per site, built from the same molecules | Sections differ in structure, not in their units |
| Takes options from uses that exist | A speculative option is never used |

A function differs by composition. An organism adds behaviour and controls around a molecule, and an option such as `link:` turns a part on or off. The agenda shows both.

```
┌───────────┐  composes  ┌───────────┐  composes  ┌──────────┐
│ Day (a)   │───────────▶│ Slot (b)  │───────────▶│ Atoms    │
└───────────┘            └───────────┘            └──────────┘
┌───────────┐  composes        ▲
│ Editor    │──────────────────┘
└───────────┘
```

- (a) The front's grid of one day; the editor is the admin's grid of one day.
- (b) One slot: its time, title, speakers, language and tags. The front draws it as a card, the editor in the plain form a drag can resize.

### Composition Checks

Parts converge: each is built once from the level below, up to a page. `DesignSystem::Composition` reads which component renders which, and its test in `bin/ci` names the place where that breaks. A component's level is the one its preview is filed under.

| Break | Found as | Mended by |
|---|---|---|
| A part is written twice | Two components put the same atoms on one ground, a `Surface`, `Strip` or `Image` | A shared molecule |
| A level is skipped | A template takes an atom other than its `Surface` or hidden `Heading` | An organism between them |
| A level is reversed | A component renders a part of a higher level | Moving the part down, or the component up |
| A part leads nowhere | No page reaches a component | Removing it |

### Computed Positions

A molecule has a root and named parts, as a ui-sdk component does ([parts and composition](https://ui-sdk.dev/docs/react/parts-and-composition)). A position computed from data, such as a slot's rows and columns, has no class that can name it.

| Position from | Carried by | Read by |
|---|---|---|
| Server data | An inline `style` | The browser |
| A script | A custom property, such as `--column` | A layout class, such as `col-(--column)` |

## Templates

A template is a kind of page and owns the page's spacing: the space between its sections and around its content. A view fills one with data, and a shell wraps every view of one site with its theme, navigation and assets.

```
┌──────────────┐  wraps  ┌──────────────┐  fills  ┌──────────────┐
│ Shell        │────────▶│ Template     │◀────────│ View         │
└──────────────┘         └──────────────┘         └──────────────┘
```

| Level | Built as | May hold |
|---|---|---|
| Shell | ERB layout | Theme, organisms around every page, its `shell` entry |
| Template | ViewComponent with slots | Organisms, placed by its own entry |
| View | ERB view | Data in a template's slots, layout classes, arrangement entries |

A view writes no margin and no look. Markup repeated on two or more views belongs to a template, an organism or a molecule.

### Landing Sections

`Templates::LandingComponent` holds the front pages as sections one after another. Each section takes a `width:` that places it and a `spacing:` above and below it, so a view writes no margin.

| `width:` | Places the section |
|---|---|
| `contained` | In the page's container, so every section shares its edges |
| `full` | Across the full width, such as a strip or a slider |

`spacing:` is a step of the spacing scale, `4`, `8` or `16`, or `none`.

An empty section takes its margin away with it.

## Catalogue

The catalogue is the finite set of parts: one row each, with its behaviour and its use. A new need first looks for its row here; a part not listed is added to the catalogue before it is built. Lookbook shows each row's preview.

| Level | Rows | Names a look |
|---|---|---|
| Atom | 29 | Yes |
| Molecule | 20 general, 10 domain | No |
| Recipe | 5 | No |
| Organism | 20 | No |
| Template | 7 | No |

### Atom Catalogue

Each atom is one part a person sees or uses, so it is the only component that names a look.

| Atom | ui-sdk part | Use |
|---|---|---|
| `Heading` | — | Names a page, a part of it or one record; `muted` for one not announced yet |
| `Text` | — | Text at a size and tone, a label or a hint |
| `Prose` | — | Rich text from the editor |
| `Link` | Native `<a>` | Goes to another page |
| `Badge` | — | A short label on a record, such as a tag; `secondary` with an icon is the one a reader looks for |
| `Ribbon` | — | A label on a slanted band: on a card's edge, as a section's title or the current page |
| `StatusIndicator` | — | A record's state: a word behind a filled or hollow square |
| `Icon` | — | A Lucide icon beside the text naming it |
| `Image` | — | An attached picture at its variant's size, its corner cut or not; hatching in the same box without a picture |
| `KeyVisual` | — | The year's slide behind a bright slanted band, a decoration; without one hatching, or a flat colour where it is `full` |
| `Embed` | — | A video, a stream or a form from another site |
| `Avatar` | Avatar | A round picture of a person |
| `Separator` | Separator | Divides content; `hatch` fills the space beside a title, a `secondary` one marks a line of text |
| `Button` | Button | Runs an action, or a link drawn as one; `floating:` sets it on a plate that keeps it apart from what scrolls beneath; bright while what it leads to is in effect |
| `Toggle` | Toggle | An option that stays pressed until it is pressed again, with how many records it holds; with an `icon:` it stands alone, such as a star |
| `Input` | Input, Number, Date, Time, Password Input | Enters text, a number, a date or a time |
| `Select`, `Checkbox`, `FileInput` | Select, Checkbox, File Input | Chooses from a list, an option, a file |
| `Radio` | Radio | Chooses one of a few options, saved with its form; one that takes effect at once is a `SegmentedControl` |
| `ColorPicker` | Color Picker, Popover | Picks a colour as a hex, or reads a typed one |
| `Surface`, `Strip` | — | The bare ground a card or panel is built on; the brand or muted strip across the page, or the bar naming a picture |

`NavItem`, `Tab`, `MenuItem` and `Segment` are one entry of a navigation, tabs, a menu or a segmented control. `Ribbon` takes its name from a label attached to an element, as in [Semantic UI](https://semantic-ui.com/elements/label.html) and [Ant Design](https://ant.design/components/badge); a title and the current page are our own uses of it. `StatusIndicator` is [Carbon's](https://carbondesignsystem.com/patterns/status-indicator-pattern/) and [Cloudscape's](https://cloudscape.design/components/status-indicator/) name.

`TableRow`, `TableCell` and `TableHeaderCell` draw a table's row, value and column header, and `TableGroup` the heading of a group of its rows, such as a day's sessions.

### Molecule Catalogue

Each molecule is one unit both sites use, so one concept is drawn one way.

| Molecule | ui-sdk component | Use |
|---|---|---|
| `Field`, `ImageField` | Field, File Input | A control with its label, hint and error; an upload |
| `Alert` | — | A status that stays until it is fixed |
| `PageHeader` | — | An admin page's title, count and description, and its actions |
| `SectionHeader` | — | The title of a part of a front page: a ribbon, a note and a hatched rule |
| `Figure` | — | A picture with its name on a bar over its foot |
| `Item` | — | One record on a quiet surface: its label or picture hung off the top corner, its content and a description; `overlap:` lays it over the picture before it |
| `Card` | — | A card on an offset plate, titled on a ribbon, with an action at its foot |
| `Callout` | — | What a page says first, on the brand panel over the foot of its slides, or against its `Hero` |
| `SegmentedControl` | Segmented Control | Picks one setting of a view; `primary` on the front |
| `ToggleGroup` | Toggle Group | Options of one kind under their label, any number of them pressed; it changes what a page shows and saves nothing |
| `Tabs` | Tabs | Links between views of one page |
| `Menu` | Menu | Actions or links from a trigger showing an avatar or a label |
| `SidebarGroup` | Collapsible | Navigation entries that expand |
| `SidebarSection` | — | A labelled group of sidebar entries, ruled off from the ones above |
| `Breadcrumb` | — | The trail from the home page to the page above |
| `RowActions` | — | The actions on one table row |
| `Toolbar` | Toolbar | Controls acting on one view, one tab stop |
| `Toast` | Toast | A notice that leaves by itself |
| `EmptyState` | — | A place with nothing in it, what comes next, and how to add; dashed in the admin, on the ground of what will fill it on the front |

`SectionHeader` is [Wix's](https://dev.wix.com/docs/wix-design-system/components/layout/section-header-component.md) name for a title with a divider, and `Card` with a header, content and footer is [shadcn/ui's](https://ui.shadcn.com/docs/components/card), as is [`Item`](https://ui.shadcn.com/docs/components/item) with its media, title and description. `Figure` is HTML's [`figure`](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/figcaption) with its caption. `Callout` is the [USWDS hero's](https://designsystem.digital.gov/templates/landing-page/) name for the box over its picture.

### Domain Molecules

A domain molecule draws one record, the same way on both sites. A record that opens is built on `Figure` or `Item`, so every one hangs its parts, opens and answers the pointer one way.

| Molecule | Use |
|---|---|
| `Agenda::Slot` | A slot in the agenda: rooms on a ribbon, title, speakers, interpretation and tags as badges; a break as a ruled line; `featured:` adds the speaker's picture; `tba:` keeps back its speakers or the whole session |
| `Agenda::Favorite` | A session in the list of a visitor's favourites: its time, rooms and title, whether it overlaps another, and its star |
| `SessionItem` | A speaker's session: its day on a ribbon, title, date, time, rooms and interpretation under icons, tags, description; `tba:` keeps back its day, time and rooms |
| `NewsItem` | A news entry in a list: its picture under a panel with its date and title; `featured:` is larger, with an excerpt |
| `SpeakerItem` | A `Figure` of a speaker, then their title; without one, those not announced yet |
| `PartnerItem` | A partner's `PartnerLogo` with its name and description, `wide:` across its level's row |
| `PartnerLogo` | A partner's logo in its frame; `linked:` stands alone and opens the partner |
| `Game` | A `Figure` of a game, then its team, video and description |
| `SectionStatusItem` | A section in a `SectionStatusForm`: what it holds, a radio for each status it can take, what it was before a change and where a missing form is set |
| `SubEventItem` | One event of the year in a description list: its name, its dates large, its place |

### Recipes

A [recipe](https://bradfrost.com/blog/post/the-art-of-design-system-recipes/) fills an existing part with one kind of data. It has no layout or look of its own, so two recipes on one part look the same; a part with its own layout is a molecule.

| Recipe | Filled part | Data |
|---|---|---|
| `Pass` | `Card` | A ticket type, its price and where it is sold, from the site's options |
| `Plan` | `Card` | A `Plan` record |
| `StreamingTrack` | `Card` | A stream's address, or that it is to be announced |
| `Block` | `Prose` or `Embed` | A `Block` record |
| `FormErrors` | `Alert` | A record's validation errors |

### Organism Catalogue

Each organism is one section of a page, built from the molecules above.

| Organism | ui-sdk component | Use |
|---|---|---|
| `Navigation` | Collapsible | The front site's header: the logo and page links under a row of tools that scrolls away; below `xl` its menus open over the whole screen, before the key visual |
| `Hero` | — | The head of a front page: the trail and the title over a faint English word, beside the key visual; lower without a title; a page's own slides whole, under a `Callout` with both |
| `Topbar` | — | The bar across the top of every admin page, in the year's dark colour: the site switch, then the account |
| `Sidebar` | Collapsible | The admin's navigation, in `SidebarSection`s, over a footer line |
| `Footer` | — | The front site's foot: the logo, the header's pages and the copyright line, beside the key visual |
| `Section` | — | A section of a front page under its `SectionHeader`; one led by a figure puts both on a panel over it, and a `split` one sets its title beside a text to read |
| `Table` | — | Records in rows; below `md` each row is a block, its values beside their columns' names |
| `Form` | — | A record's errors, fields on panels, and actions |
| `Dialog`, `AlertDialog` | Dialog, Alert Dialog | A focused task: at the `center` over the page, or in the `corner` beside it, a sheet below `lg`; a confirmation |
| `Agenda::Day` | — | A day: a grid of rooms by time beside a column of periods, below lg a list under start-time ribbons |
| `Agenda::Panel` | Dialog, Toggle Group, Segmented Control | Buttons in the corner of the agenda: jump to now, narrow every day to the rooms, languages and tags picked, and the favourites, with a link that carries them to another device |
| `Agenda::Editor` | Our own primitive | One day of the agenda as an editable grid; on a phone a slot scrolls the page and opens its form, and drags from `md` |
| `Slider` | Carousel | The slides at the top of the home page, which shows a `Hero` until it has any, and of the indie space and night market in their `Hero` |
| `SubEventList` | — | When and where the year's events take place and the way to its tickets, on a `Callout` over the home page's slides; undecided until it has any |
| `PlanList`, `PartnerGroup` | — | Offers or partners of one kind; without offers, that the tickets are to be announced |
| `NewsArticle` | — | One news article |
| `SpeakerProfile` | — | One speaker: their picture beside their name, title and description |
| `SubmissionForm` | — | Where the year takes proposals or indie games: the form on a bright plate, in a `split` section, or that entries are not open yet |
| `SectionStatusForm` | Radio, Table | What the public sees of each section of a year's site: presets, a row a section, and the changes not saved yet |
| `SectionStatusList` | — | What the public sees of each section now, to read, and the way to change it |

`Hero` is [Primer Brand's](https://primer.style/brand/components/Hero/) name for the head of a page.

### Template Catalogue

Each template is one kind of page, shared by both sites.

| Template | Holds | Views |
|---|---|---|
| `List` | `PageHeader`, a `Table` in a `Surface` | Admin indexes |
| `Form` | `PageHeader`, a `Form` on its panels | Admin new and edit |
| `SignIn` | A narrow `Surface` holding `PageHeader`, a `Form` and a secondary action | Sign-in, passkey enrolment, agent approval |
| `Workspace` | `PageHeader`, a `Toolbar` above one work area | The agenda editor |
| `Article` | An article over the foot of its `Hero`, above related entries | A news article |
| `Profile` | A person over the foot of its `Hero`, then their sessions | A speaker |
| `Landing` | A `Hero`, then sections one after another | Other front pages |

## Behaviour

The behaviour axis decides who drives a part, in this order.

| Driver | Drives | Example |
|---|---|---|
| Native element | Its own behaviour, inside the ui-sdk part that wraps it | `<button>`, `<input>`, `<a>` |
| ui-sdk part | Keys, focus, ARIA and state attributes for the person's task | Button, Dialog, Menu, Tabs |
| Stimulus controller | Glue: from a part's events to its properties or to the server | `agenda-editor` |

A task listed in [ui-sdk's component table](https://unpkg.com/@ui-sdk/core/skills/ui-sdk/references/build-interface.md) uses that component, with the native element inside it where ui-sdk wraps one. Checkbox, Radio Group, Select, File Input and Segmented Control join the form once upgraded, so a page with them needs JavaScript, as every admin page does. A task it does not list, such as dragging slots across rooms, gets a primitive of our own. A link or plain content needs no part. A widget `role` such as `menu`, `dialog` or `tablist` comes only from a ui-sdk part.

### Glue Controllers

A Stimulus controller listens to a part's documented events, or to a media query, and sets the part's documented properties or talks to the server. It holds no state that a part's attributes do not show. Events do not bubble, so the action sits on the part itself.

| Glue | Listens to | Sets |
|---|---|---|
| Slide interval | The carousel's `pagechange` | Its `interval`, from the slide |
| Room range | The checkbox group's `valuechange` | Its `value`, with the rooms between |
| Agenda editor | The editor's change events and its scale's `valuechange` | A request to the server |
| Agenda filter | The panel's toggle groups' `valuechange` | Every day's slots' `hidden` and `data-unmatched`, `--agenda-columns`, and the picks kept in the browser |
| Agenda favourites | The stars' `pressedchange`, a link's fragment | Every star's `pressed`, `data-favorite`, the list's `hidden`, and the favourites kept in the browser |
| Agenda panel | The panel's buttons and tabs | The page in view, by `hidden` |
| Agenda now | The clock, each minute, in the day's time zone | `aria-current="time"`, and the jump's `hidden` |
| Page transition | Turbo's visits and renders | `data-shared`, `data-entering` and `--enter-delay` |
| Palette | A preset button | Every picker's value |
| Section status form | A status group's `valuechange`, a preset button | Its row's notes and the count of changes; every group's value |
| Tabs | The tabs' `valuechange` | A visit to the chosen tab's page |
| Dialog | The dialog's close | Its frame, emptied |
| Dialog breakpoint | The `lg` media query | The corner dialog's `modal` and `presentation` |
| Confirm | `Turbo.config.forms.confirm` | The alert dialog's message and confirm label |
| Toast | A flash rendered into the region | A toast, timed for a notice |
| Sidebar, menu breakpoint | The `lg` or `xl` media query | The collapsible, open on a wide screen |

| Bundle | Controllers |
|---|---|
| `app/javascript/application.js` | `app/javascript/controllers/` |
| `app/javascript/admin.js` | `app/assets/javascripts/controllers/` |

### Elements

Our own primitives are custom elements in `app/assets/javascripts/elements/`, built from ui-sdk's behaviours. The server renders a root and its parts as tags, and each upgraded part writes its `role`, `tabindex` and state attributes, with `data-slot="<primitive>-<part>"`.

```erb
<%= tag.agenda_editor(data: { controller: "agenda-editor", action: "slotchange->agenda-editor#moveSlot" }) do %>
```

| Concern | Owner |
|---|---|
| State, keys, pointer, drag preview | The primitive |
| Saving a change | The Stimulus controller on the root, from the primitive's events |
| Parts through a morph | `turbo_parts.js` keeps their attributes and gives focus back to a moved part |
| Matching a moved part | A `dom_id` on each part that renders a record |

### Dialogs

The admin opens two kinds of dialog.

| Dialog | Opened by | Closed by |
|---|---|---|
| `AlertDialog` | A `confirm:` button | Cancel, confirm, Escape |
| `Dialog` | Its frame showing it | Close, cancel, Escape, outside click, a save |

The admin shell holds one `AlertDialog`. `Turbo.config.forms.confirm` asks through it, so every `confirm:` button uses it instead of the browser's dialog. The confirm button takes the pressed button's accessible name.

Day, room and slot forms render only inside a `Dialog`, through `admin_form_panel`, in the agenda editor's turbo-frame. Asked for on their own, they redirect to the editor at their day. A save answers with a page refresh, which takes the dialog away and shows its notice as a toast. An edit dialog puts its delete button beside the title, outside the form.

### Drag Writes

The agenda editor saves each drag, or each change made from the keyboard, at once. Each drag finds one target under the pointer, and both the drawing and the drop follow it. A drop with no target changes nothing. Its controller fills one hidden writer form and submits it into the dialog's frame, so Turbo carries the method and the authenticity token. The form marks the change as dragged, and its refresh shows no notice, since the grid already shows the change.

| Change | Drag or keys | Sends |
|---|---|---|
| Draw a slot | Over the rooms | The new slot's form, filled in |
| Move or resize a slot | The slot, with its session, or its edge; arrows, Shift and arrows | The slot's time and rooms |
| Place a session | Onto an empty slot or the rooms; Space, Left or Right, Space | The session into the slot, or a new slot's form |
| Unschedule a session | Its slot onto the unscheduled ones | The slot without its session, in place |
| Reorder rooms | A room's name; Space, Left or Right, Space | The room's new column |

### Carried Parts

A scheduled session is part of its slot, and only an unscheduled one is carried, into an empty slot or onto the rooms.

| Moment | Shows |
|---|---|
| Carrying | A dashed place, and a `floating` copy following the pointer |
| Escape | The part back in its place |
| A save | The editor refreshed |
| A refused change | Its form, with the reason |

An empty slot dropped on the unscheduled ones changes nothing.

## Forms

`Ui::FormBuilder` renders every control through its atom, such as `Ui::InputComponent`, and the molecules around it, inside the `Form` organism. It keeps Rails' conventions around the ui-sdk controls. A check box still sends its hidden unchecked value first, and a server error sets the `Field`'s `invalid` and fills its error.

```erb
<%= f.errors %>
<%= f.panels do |panels| %>
  <% panels.with_aside do %>
    <%= f.field(:order, hint: t('.order_hint')) { f.number_field :order } %>
  <% end %>
  <%= f.field(:title) { f.text_field :title } %>
<% end %>
<%= f.actions(bar: true) do %>
  <%= f.submit %>
<% end %>
```

| Builder method | Renders |
|---|---|
| `panels` | A page's fields on `Surface`s: what the record is about, and beside it an `aside` for each group set once, such as a picture or the order |
| `body` | The fields of a dialog or a group, one rhythm apart, in 1–3 columns |
| `field` | Label, control and hint in `Ui::FieldComponent`; an image's hint is the size to upload, read from its variants |
| `check_box_field` | A checkbox before its label |
| `collection_radio_buttons` | A `Ui::RadioComponent` and its label for each option, in one group |
| `image_field` | File input, the attached image at `variant:` and remove checkbox |
| `color_field` | `Ui::ColorPickerComponent`, from `default:` when the record has no colour |
| `errors` | `FormErrors` |
| `actions` | The actions under a rule; `bar:` keeps a page's in sight at the foot of the screen |

An input is as wide as its value needs: a number, date or time by itself, a short text such as a name through `width:`.

Admin controllers set it as the default builder. A form outside them passes `builder: Ui::FormBuilder` ([ViewComponent known issues](https://viewcomponent.org/known_issues.html)).

## Test Hooks

A test finds an element through `data-testid`, never through a look class. `test_id` renders the attribute only in the test environment, so production markup carries none.

```erb
<%= tag.div(class: look(:game, :team), **test_id("game-team")) do %>
```

| Side | Uses |
|---|---|
| Markup | `**test_id("name")` from `LooksHelper` |
| Capybara | `Capybara.test_id = "data-testid"`, in `test/support/capybara.rb` |
| Component test | `assert_selector "[data-testid=name]"` |

## Previews

Every component, domain components included, has a Lookbook preview under `test/components/previews/`, mirroring its namespace. A part that exists only inside another, as a `NavItem`, `TableCell`, `MenuItem`, `Segment` or `Tab`, shows on that one's preview. Previews build unsaved records, so they show the same page in development and in tests.

| Part of a preview | Shows in Lookbook |
|---|---|
| Comment above the class and each scenario | Notes: its level and where it is used |
| `@logical_path` | Its level's group: atoms, molecules, recipes, organisms, templates |
| `@param` for each axis | Params that switch every value |
| `@display theme` | The site a domain component belongs to; a shared part has none |
| `@display max_width` | The width of its real container |
| Template with the parts inside their root | Slot content, which a preview's `render` drops |

A `@param` lists an axis's values from the registry, as `DesignSystem.registry.values(:landing, :width)`, so it never offers one that is gone; a value only one site uses may be a scenario of its own name instead. An atom's preview offers its own axes and states only; where it is used shows on the previews of the parts above it. A scenario opens a state through the component's own argument. The two sites are two palettes of one system, so a shared part has no scenario for a site: the toolbar switches its theme.

### Files

| Item | Location |
|---|---|
| Component | `app/components/ui/button_component.rb` |
| Preview | `test/components/previews/ui/button_component_preview.rb` |
| Test | `test/components/ui/button_component_test.rb` |

Lookbook runs at `/lookbook` in development.

## Checks

`bin/ci` checks the rules that markup can break. The Herb rule and the cop read the same layout patterns and tokens as the registry.

| Rule | Check |
|---|---|
| A hand-written class is layout | Herb rule `design-system-layout-only`, RuboCop `DesignSystem/LayoutOnly` |
| Every registry class is a token, keyword, vendor class or layout | Registry loading, `DesignSystem::RegistryTest` |
| No token rewrites a layout class | Registry loading, `DesignSystem::RegistryTest` |
| Every token has an allowed name and a use | `DesignSystem::TokenNamesTest` |
| `theme.css` holds tokens only | `DesignSystem::StylesheetTest` |
| Translations hold text only | `DesignSystem::TranslationsTest` |
| Every source adds no look the registry lacks | `DesignSystem::BuildTest` |
| Widget roles only from ui-sdk parts | Herb rule `design-system-hand-rolled-role` |
| Scripts style only through attributes and custom properties | ESLint `no-restricted-syntax` |
| Every preview renders, with Notes and Params | `Ui::PreviewsTest` |
| One `h1` per page, no skipped level | `PageOutlineTest` |
| Markup, ERB and accessibility | Herb's default rules |

### Check Scope

Each check runs where the classes it reads are written, and again before code leaves the machine.

| Check | Reads | Runs on |
|---|---|---|
| `design-system-layout-only` | `app/views`, `app/components`, previews | Edit hook, pre-commit, `bin/ci` |
| `DesignSystem/LayoutOnly` | `class:` pairs, `class_names`, `token_list` in `app/**/*.rb`, previews | Edit hook, pre-commit, `bin/ci` |
| Strict registry | Every `look(..., class:)` rendered | Development and test |
| `DesignSystem::BuildTest` | Tailwind's output, registry only against every source and translation | `bin/ci` |

`BuildTest` catches a look any linter misses, since Tailwind sees every file the linters skip.

`.herb/design-system.mjs` reads the layout list from the registry for Herb, as `lib/design_system/classifier.rb` does for Ruby. `.herb.yml` turns off only the default rules that contradict Rails idioms, each with its reason.
