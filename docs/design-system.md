# Design System

The front site and the admin share one design system: one set of rules, one token vocabulary and one set of components. No component belongs to a site. Where the sites must differ, a theme gives a different value, or a marked variant gives a different structure.

| Site part | Shells | Theme |
|---|---|---|
| Front | `application`, `preview` | `front` |
| Admin | `admin`, `admin_login` | `admin` |

## Two Axes

Every part sits on two axes. The behaviour axis follows [ui-sdk](https://ui-sdk.dev/docs/core) and sorts parts by what a person does with them. The visual axis follows [Atomic Design](https://atomicdesign.bradfrost.com/chapter-2/) and sorts parts by what they are made of.

| Axis | Asks | Decides |
|---|---|---|
| Behaviour | What does the person do with it? | Who drives it: native element, ui-sdk part, Stimulus |
| Visual | What is it made of? | Its level, and whether it may own a look |

The two axes meet in one part. A ui-sdk part, such as a button, is drawn by one atom. A ui-sdk component made of parts, such as a dialog, is drawn by a molecule or an organism with the same parts.

## Visual Levels

A page is built from the top down, and each level uses only the levels below it.

```
┌──────────┐ fills ┌──────────┐ places ┌──────────┐ composes ┌──────────┐ composes ┌──────────┐ reads ┌───────┐
│ Page (a) │──────▶│ Template │───────▶│ Organism │─────────▶│ Molecule │─────────▶│ Atom     │──────▶│ Token │
└──────────┘       └──────────┘        └──────────┘          └──────────┘          └──────────┘       └───────┘
```

- (a) A view in `app/views`, inside a shell from `app/views/layouts`.

| Level | Holds | Owns a look |
|---|---|---|
| Token | A named design value | It is the value |
| Atom | One part with its states | Yes, the only level that does |
| Molecule | Atoms forming one unit, such as a field or an agenda slot | No |
| Organism | A section of molecules, such as an agenda day or a sidebar | No |
| Template | A kind of page, such as a list or a form | No |
| Page | One page, filling a template with data | No |

### Placement

A level is recorded in the catalogue, not in a folder name.

| Part | Location | Name |
|---|---|---|
| Atom, molecule, organism for any record | `app/components/ui/` | `Ui::<Name>Component` |
| Molecule or organism for one domain | `app/components/<domain>/` | `Agenda::SlotComponent` |
| Template | `app/components/templates/` | `Templates::<Kind>Component` |
| Shell | `app/views/layouts/` | `admin`, `application` |
| Page | `app/views/` | `admin/news/index` |

## Tokens

A token names a design decision by its role. Every look value an atom uses reads a CSS variable, so a theme, and later a site's key visual, changes values without touching markup.

```
┌─────────────┐ defaults ┌─────────────────┐ defaults ┌─────────────┐ maps ┌──────────────┐ reads ┌──────┐
│ Palette (a) │◀─────────│ Theme token (b) │◀─────────│ Part token  │◀─────│ @theme (c)   │◀──────│ Atom │
└─────────────┘          └─────────────────┘          └─────────────┘      └──────────────┘       └──────┘
```

- (a) Tailwind's colours and scales.
- (b) `--theme-*`, set per `data-theme`, which a site may override.
- (c) `@theme inline` in `theme.css`, which turns a variable into a utility such as `bg-card`.

Each foundation below is a finite set of roles, and each role is one utility reading one variable. A value outside these sets is not part of the design, so markup never names a palette colour (`bg-blue-600`) or an arbitrary value (`w-[20px]`).

### Part Tokens

A part token gives one part a value of its own, which a theme or a site can change without changing other parts. It defaults to a theme token, so it adds a name without adding a decision.

```css
@theme inline {
  --color-slot: var(--slot-surface);
}

:root { --slot-surface: var(--theme-card); }
```

An atom then draws with `bg-slot`. A part token is added when a theme or a site needs to change that part alone. Until then, the part uses the foundations.

## Foundations

The foundations are every kind of look decision, following the foundations of [Carbon](https://carbondesignsystem.com/elements/spacing/overview/), [Material 3](https://m3.material.io/styles) and [shadcn/ui](https://ui.shadcn.com/docs/theming). Atomic Design places them below atoms, as values an atom applies ([Design Tokens + Atomic Design](https://bradfrost.com/blog/post/design-tokens-atomic-design-%E2%9D%A4%EF%B8%8F/)).

| Foundation | Roles | Utility |
|---|---|---|
| Colour | 17 roles, their pairs and derived states | `bg-card`, `hover:bg-primary-hover` |
| Type | 6 roles | `text-body` |
| Spacing | 8 steps | `p-4`, `gap-2` |
| Shape | 4 roles | `rounded-control` |
| Elevation | 4 levels | `shadow-raised` |
| Border | 2 widths, 2 styles | `border`, `border-dashed` |
| Size | 4 control sizes, 3 icon sizes | `h-9`, `size-4` |
| Layer | 3 layers | `z-raised` |
| Motion | 1 duration, 1 easing | `duration-base` |
| Breakpoint | Tailwind's 5 | `lg:` |

A theme sets every role's value in `theme.css`, so the two sites differ by value only.

### Colour Roles

Each role has one use, following [shadcn/ui theming](https://ui.shadcn.com/docs/theming): a surface role and its `-foreground` pair. Two roles may share a value in a theme; markup still picks the role by its use.

| Role | Use |
|---|---|
| `background`, `foreground` | The page and its text |
| `card` | A surface resting on the page |
| `popover` | A surface floating above the page |
| `primary` | The main action, and the mark of an item in use |
| `secondary` | A filled surface of lower emphasis |
| `muted` | A quiet surface; `muted-foreground` for secondary text |
| `accent` | An interactive item under the pointer or carried |
| `selected` | The current or selected item |
| `border`, `input`, `ring` | Edges, form fields and focus |
| `destructive`, `success`, `warning`, `info` | Status, with `-muted` for its quiet surface |
| `scrim` | The shade behind a dialog |

A state colour, such as `primary-hover`, is a token derived from its role, never a colour picked on its own. The mix is a variable, so a theme tunes every state at once. Markup never adds an opacity modifier such as `/90`.

```css
@theme inline {
  --color-primary-hover: color-mix(in oklab, var(--theme-primary) var(--state-hover), var(--theme-foreground));
  --color-scrim: color-mix(in oklab, var(--theme-foreground) var(--state-scrim), transparent);
}
```

### Type Roles

Type is named by use, as Material 3 and Carbon name it, never by size. One utility sets the size, line height and weight together. Each role points at a step of Tailwind's rem scale, and a theme picks the step.

| Role | Use |
|---|---|
| `display` | The one statement opening a front page |
| `headline` | A page's title |
| `title` | A section's or a card's title |
| `body` | Running text and table cells |
| `label` | Controls, navigation and form labels |
| `caption` | Times, counts and secondary details |

`font-medium` and `font-semibold` emphasise a word inside a role; no other weight is used.

```css
@theme inline {
  --text-caption: var(--type-caption);
  --text-caption--line-height: var(--type-caption-leading);
  --text-caption--font-weight: var(--type-caption-weight);
}

[data-theme="front"] { --type-caption: var(--text-sm); --type-caption-leading: var(--text-sm--line-height); }
```

### Spacing

Spacing uses eight steps of Tailwind's scale, each a multiple of `--spacing`. A theme changes density by changing `--spacing`. `0`, `auto` and the hairline `px` are not steps and stay allowed.

| Step | Size | Use |
|---|---|---|
| `1` | 4px | Inside a compact part, such as a badge |
| `2` | 8px | Between an icon and its text; between a label and its control |
| `3` | 12px | Inside a small control, sideways |
| `4` | 16px | Inside a control, sideways; between parts of a molecule |
| `6` | 24px | Between molecules; inside a card |
| `8` | 32px | Between sections of a page |
| `12` | 48px | Around a front section |
| `16` | 64px | Around a front band |

### Shape

A shape role names the kind of part it rounds, as Material 3 assigns a corner size to each component family.

| Role | Rounds |
|---|---|
| `rounded-none` | A full-width band or bar |
| `rounded-control` | Buttons, inputs, menu and navigation items |
| `rounded-surface` | Cards, dialogs, menus and slots |
| `rounded-full` | Badges, avatars and pill controls |

### Elevation

An elevation level says how far a surface sits above the page; its shadow is a variable, so a theme may flatten it.

| Level | Utility | Lifts |
|---|---|---|
| Flat | none | The page and bands |
| Raised | `shadow-raised` | A card resting on the page |
| Floating | `shadow-floating` | A menu, a popover, a moved or carried part |
| Modal | `shadow-modal` | A dialog |

### Border

A border is one pixel wide; a two-pixel border marks the item in use, such as the current tab. A solid border frames a part, and a dashed border marks a place still empty or a drop zone. A border draws in `border`, `input` or a status role; on a filled surface, such as the primary band, it draws in that surface's `-foreground`.

| Width | Style | Draws |
|---|---|---|
| `border` | Solid | A frame or a rule |
| `border` | `border-dashed` | An empty place, a drop zone |
| `border-2` | Solid | The mark of the item in use |

### Size

A control's height and an icon's box come from a fixed set of sizes, so controls side by side line up.

| Size | Control height | Icon box |
|---|---|---|
| `sm` | `h-8` | `size-3.5` |
| `md` | `h-9` | `size-4` |
| `lg` | `h-10` | `size-5` |
| `xl` | `h-12` | `size-5` |

A font icon's glyph fills its box through `glyph-*`, such as `size-4 glyph-4`. An image's box comes from its variant, and a content width from Tailwind's `max-w-*` containers.

### Surfaces

A panel is a surface role and an elevation level, drawn by the `Card` atom. shadcn/ui and Material 3 likewise treat surfaces as roles that components apply.

| Panel | Surface | Elevation |
|---|---|---|
| Card on the page | `card` | Raised |
| Menu, popover, drag copy | `popover` | Floating |
| Dialog | `popover` | Modal |
| Dialog backdrop | `scrim` | Flat |
| Sidebar | `card` | Flat |
| Tab or segment track | `muted` | Flat |

### Layers and Motion

Parts stack in three layers above the page, and every change animates with one duration and one easing. Motion stops under `prefers-reduced-motion`.

| Role | Utility | Use |
|---|---|---|
| Raised layer | `z-raised` | A moved part above its neighbours |
| Sticky layer | `z-sticky` | The sticky header |
| Overlay layer | `z-overlay` | Menus, popovers and dialogs |
| Duration | `duration-base` | Every transition |
| Easing | `ease-base` | Every transition |

Tailwind has no theme namespace for layers or durations, so `z-raised` and `duration-base` are `@utility` rules in `theme.css`, reading `--layer-*` and `--motion-duration`. `opacity-50` draws a disabled or carried part; no other opacity is used.

### Interaction States

A state changes a part through the role made for it, never through a role that means something else.

| State | Draws with | `Ui::States` |
|---|---|---|
| Hover | `accent`, or a filled role's derived `-hover` token | `HOVER` |
| Current, selected | `selected` | `CURRENT`, `SELECTED` |
| Focus | `ring` | `FOCUS` |
| Disabled | `opacity-50` | `DISABLED` |
| Carried | The source fades; its copy is a `popover` surface | `CARRIED` |
| Moved, resized | `shadow-floating` and `z-raised` | `MOVED` |
| Drop target | `accent` with a `primary` edge | `DROP_TARGET` |

## Themes

A theme sets the value of every theme token for one site. Both themes define the same names, so any part renders in either.

```css
[data-theme="front"] { --theme-primary: var(--color-red-500); }
[data-theme="admin"] { --theme-primary: var(--color-blue-600); }
```

Each shell sets `data-theme` on `<body>`. `@theme inline` resolves the variable where a utility is used, so one build serves both themes ([Tailwind theme variables](https://tailwindcss.com/docs/theme)). A theme may also override a scale variable, such as `--radius-md`, or a part token.

### Site Divergence

The sites differ in one of two ways, and each has one place.

| Difference | Example | Place |
|---|---|---|
| Value | Colour, radius, shadow, font | The theme's variables in `theme.css` |
| Structure | A part shows or arranges differently | A `front:` or `admin:` variant inside an atom |

The `front` and `admin` variants are `@custom-variant`s on `data-theme`. Only atoms use them, and each use is listed in this section with its reason; none exists yet.

A part used by only one site, such as the sidebar, stays neutral: it takes its look from the theme like any other part.

## Atoms

An atom renders one part: a button, a badge, an input. It owns that part's look in every state, and it is neutral to the site.

| Rule | Reason |
|---|---|
| Takes no slots; a frame atom may render an `Icon` or a `Heading` | Its parts are fixed |
| Draws only with tokens: no site name, no hard-coded value | A theme changes it |
| Styles states from attributes: `aria-*`, `data-*`, `disabled` | State and look never disagree |
| Names every control: visible label or `aria-label` | Assistive technology can announce it |

States use Tailwind's attribute variants, such as `aria-selected:` and `data-open:`. A state Tailwind has no variant for gets a `@custom-variant` in `theme.css`.

### Variant Axes

Each argument that picks a look is one axis, backed by a constant named after it. Classes every value shares sit in `BASE`.

```ruby
BASE = "items-center justify-center gap-1 #{States::FOCUS} #{States::DISABLED}"
VARIANTS = { primary: "bg-primary text-primary-foreground", outline: "border border-input" }.freeze
SIZES = { sm: "inline-flex h-8 px-3 text-sm", md: "inline-flex h-9 px-4 text-sm" }.freeze
```

An axis sets only its own properties, so switching one axis never moves another. A variant names a difference of meaning within one theme, such as `primary` and `outline`. It never names a site; a site's look is a theme value. A state is an attribute, never a variant.

### Size and Spacing

A part's box comes from its content or its arguments, so it looks the same in any container.

| Part | Owns | Leaves to its parent |
|---|---|---|
| Atom | Display, size, inner padding | Its outer margin |
| Frame atom | Gap between children, its padding, overflow | Where it sits |
| Image | Width and height of its variant | Scaling down in a narrow container |

A frame atom, such as a card, wraps the content it is given and spaces it with `gap`. A caller places a part with a margin passed in `class:`.

### States

`Ui::States` holds the classes each state draws, so every control shows it the same way. It belongs to the atoms, so the look checks pass it as they pass an atom.

| Constant | State | Set by |
|---|---|---|
| `FOCUS` | Keyboard focus | `:focus-visible` |
| `DISABLED` | Unavailable | `disabled` |
| `INVALID` | Failed validation | `aria-invalid`, from `field_error_proc` |
| `CURRENT` | The current page or item | `aria-current` |
| `HOVER` | Under the pointer | `:hover` |
| `HIGHLIGHTED` | Under the pointer or keys in a ui-sdk list or menu | `data-highlighted` |
| `SELECTED` | Picked up or chosen in a list | `aria-selected` |
| `CARRIED` | Grabbed and carried to another list | `data-dragging`, `data-drag-preview` |
| `MOVED` | Following the pointer itself | `data-dragging`, `data-resizing` |
| `REORDERED` | Grabbed and moved along its row | `data-dragging`, `--drag-x` |
| `RESIZED` | Taking the box the drag gives it | `data-resizing`, `--resize-*` |
| `DROP_TARGET` | Where a drop would land | `data-active` |
| `EMPTY` | A place with nothing in it yet | `data-empty` |

A collapsed region is `hidden` or `inert`, so the keyboard skips it.

## Molecules and Organisms

A molecule forms one unit from atoms, and an organism forms a section from molecules. Neither owns a look: both arrange and space the parts below them.

| Rule | Reason |
|---|---|
| Takes parts through slots, not HTML arguments | Rails escapes slot content ([ViewComponent](https://viewcomponent.org/best_practices.html)) |
| Arranges and spaces only: `flex`, `grid`, `gap-*`, `p-*` | Every look has one owner, the atom |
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

- (a) The front's table of one day; the editor is the admin's grid of one day.
- (b) One slot: its time, title, speakers, language and tags.

A molecule has a root and named parts, as a ui-sdk component does ([parts and composition](https://ui-sdk.dev/docs/react/parts-and-composition)). A position computed from data, such as a slot's rows and columns, goes in an inline `style`, since no class can name it. A script that computes one sets a custom property, such as `--row`, which a class like `row-(--row)` reads.

## Templates and Pages

A template is a kind of page, shared by both sites; a page fills one with data. A shell wraps every page of one site with its theme, navigation and assets.

```
┌──────────────┐  wraps  ┌──────────────┐  fills  ┌──────────────┐
│ Shell        │────────▶│ Template     │◀────────│ Page         │
└──────────────┘         └──────────────┘         └──────────────┘
```

| Level | Built as | May hold |
|---|---|---|
| Shell | ERB layout | Theme, organisms around every page |
| Template | ViewComponent with slots | Organisms arranged: `flex`, `grid`, `gap-*`, `p-*` |
| Page | ERB view | Data put into a template's slots, one-off content |

A page arranges nothing of its own beyond one-off content. Markup repeated on two or more pages belongs to a template, an organism or a molecule.

## Catalogue

The catalogue is the finite set of parts: one row each, with its behaviour and its use. A new need first looks for its row here; a part not listed is added to the catalogue before it is built. Lookbook shows each row's preview.

| Level | Rows | Owns a look |
|---|---|---|
| Atom | 28 | Yes |
| Molecule | 14 general, 10 domain | No |
| Organism | 15 | No |
| Template | 5 | No |

### Atoms

Each atom is one part a person sees or uses, so it is the only place a look is written.

| Atom | ui-sdk part | Use |
|---|---|---|
| `Heading` | — | Names a page or a section at a type role |
| `Text` | — | A run of text at a type role and tone |
| `Prose` | — | Rich text from the editor |
| `Link` | Native `<a>` | Goes to another page |
| `Badge` | — | A short label on a record |
| `Icon` | — | A glyph beside the text naming it |
| `Image` | — | An attached picture at its variant's size |
| `Embed` | — | A video or a stream from another site |
| `Avatar` | Avatar | A round picture of a person or the site |
| `Separator` | Separator | Divides content |
| `Button` | Button | Runs an action, or a link drawn as one |
| `Input` | Input, Textarea, Number, Date, Time, Password Input | Enters text, a number, a date, a time or a password |
| `Select` | Select | Chooses from a popup list |
| `Checkbox` | Checkbox | Turns one option on or off |
| `FileInput` | File Input | Chooses a file |
| `Label` | Label | Names a control |
| `Hint` | Field description | Describes a control |
| `Card` | — | A surface resting on the page |
| `Band` | — | A full-width strip in the primary colour |
| `Topbar` | — | The bar across the top of a page |
| `Alert` | — | Announces a status |
| `NavItem` | Navigation link | One entry of a navigation, marked current |
| `Tab` | Tabs tab | One view of a page, marked current |
| `MenuItem` | Menu item | One action or link in a menu |
| `Segment` | Segmented Control item | One option of a segmented control |
| `TableRow`, `TableCell`, `TableHeaderCell` | — | One row, value or column of a table |

### Molecules

Each molecule is one unit both sites use, so one concept is drawn one way.

| Molecule | ui-sdk component | Use |
|---|---|---|
| `Field` | Field | A control with its label, hint and error |
| `ImageField` | Field, File Input | An upload with its current image and removal |
| `FormErrors` | — | A record's errors above its form |
| `PageHeader` | — | A page's title and description |
| `OutlineCard` | — | A titled card with an action at its foot |
| `SegmentedControl` | Segmented Control | Picks one setting of a view |
| `Tabs` | Tabs | Links between views of one page |
| `Menu` | Menu | Actions or links from a button |
| `NavGroup` | Collapsible | Navigation entries that expand |
| `Breadcrumb` | — | The trail from the home page |
| `RowActions` | — | The actions on one table row |
| `Toolbar` | Toolbar | Controls acting on one view, one tab stop |
| `Toast` | Toast | A notice that leaves by itself |
| `EmptyState` | — | What a list shows with nothing in it, and how to add |

### Domain Molecules

A domain molecule draws one record, the same way on both sites.

| Molecule | Use |
|---|---|
| `Agenda::Slot` | A slot: time, title, speakers, language, tags |
| `NewsItem` | A news entry, in a list or beside an article |
| `NewsThumbnail` | A news picture with its date |
| `SpeakerItem` | A speaker's picture, name and title |
| `PartnerItem` | A partner's logo, alone or with its description |
| `Game` | A game: picture, team, video and description |
| `Pass`, `Plan`, `StreamingTrack` | An offer in an `OutlineCard` |
| `Block` | Rich text or a stream player |

### Organisms

Each organism is one section of a page, built from the molecules above.

| Organism | ui-sdk component | Use |
|---|---|---|
| `Navigation` | Collapsible | The front site's header |
| `Sidebar` | — | The admin's navigation |
| `Footer` | — | The front site's foot |
| `Section` | — | A titled section of a front page |
| `Table` | — | Records in rows |
| `Form` | — | Errors, fields and actions of one record |
| `Dialog` | Dialog | A focused task over the page |
| `AlertDialog` | Alert Dialog | Confirms an action |
| `Agenda::Day` | — | One day of the agenda as a table |
| `Agenda::Editor` | Our own primitive | One day of the agenda as an editable grid |
| `Slider` | Carousel | The slides at the top of a page |
| `PlanList`, `PartnerGroup` | — | Offers or partners of one kind |
| `NewsArticle` | — | One news article |
| `ProposalForm` | — | The call for proposals |

### Templates

Each template is one kind of page, shared by both sites.

| Template | Holds | Pages |
|---|---|---|
| `List` | `PageHeader`, a `Table` in a `Card` | Admin indexes |
| `Form` | `PageHeader`, a `Form` in a `Card` | Admin new and edit, sign-in |
| `Editor` | `PageHeader`, one editing organism | The agenda editor |
| `Article` | An article beside related entries | A news article |
| `Landing` | `Section`s one after another | Front pages |

## Behaviour

The behaviour axis decides who drives a part, in this order.

| Driver | Drives | Example |
|---|---|---|
| Native element | Its own behaviour, inside the ui-sdk part that wraps it | `<button>`, `<input>`, `<a>` |
| ui-sdk part | Keys, focus, ARIA and state attributes for the person's task | Button, Dialog, Menu, Tabs |
| Stimulus controller | Glue: from a part's events to its properties or to the server | `agenda-editor` |

A task listed in [ui-sdk's component table](https://unpkg.com/@ui-sdk/core/skills/ui-sdk/references/build-interface.md) uses that component, with the native element inside it where ui-sdk wraps one. Checkbox, Select, File Input and Segmented Control have no native element and join the form once upgraded. A page with them needs JavaScript, as every admin page does. A task it does not list, such as dragging slots across rooms, gets a primitive of our own built from ui-sdk's behaviours. A link or plain content needs no part. A `role` such as `menu`, `dialog` or `tablist` comes only from a ui-sdk part.

### Glue Controllers

A Stimulus controller listens to a part's documented events, or to a media query, and sets the part's documented properties or talks to the server. It holds no state that a part's attributes do not show. Events do not bubble, so the action sits on the part itself.

| Glue | Listens to | Sets |
|---|---|---|
| Slide interval | The carousel's `pagechange` | Its `interval`, from the slide |
| Room range | The checkbox group's `valuechange` | Its `value`, with the rooms between |
| Agenda editor | The editor's change events and its scale's `valuechange` | A request to the server |
| Tabs | The tabs' `valuechange` | A visit to the chosen tab's page |
| Dialog | The dialog's close | Its frame, emptied |
| Confirm | `Turbo.config.forms.confirm` | The alert dialog's message and confirm label |
| Toast | A flash rendered into the region | A toast, timed for a notice |
| Sidebar, menu breakpoint | The `lg` or `xl` media query | The collapsible, open on a wide screen |

| Bundle | Controllers |
|---|---|
| `app/javascript/application.js` | `app/javascript/controllers/` |
| `app/javascript/admin.js` | `app/assets/javascripts/controllers/` |

### Primitive Elements

Our own primitives are custom elements in `app/assets/javascripts/elements/`. The server renders a root and its parts as tags, and each upgraded part writes its `role`, `tabindex` and state attributes, with `data-slot="<primitive>-<part>"`.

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

Day, room and slot forms render only inside a `Dialog`, through `admin_form_panel`, in the agenda editor's turbo-frame. Asked for on their own, they redirect to the editor at their day. A save answers with a page refresh, which takes the dialog away. An edit dialog puts its delete button beside the title, outside the form.

### Drag Writes

The agenda editor saves each drag, or each change made from the keyboard, at once. Each drag finds one target under the pointer, and both the drawing and the drop follow it. A drop with no target changes nothing. Its controller fills one hidden writer form and submits it into the dialog's frame, so Turbo carries the method and the authenticity token.

| Change | Drag or keys | Sends |
|---|---|---|
| Draw a slot | Over the rooms | The new slot's form, filled in |
| Move or resize a slot | The slot, with its session, or its edge; arrows, Shift and arrows | The slot's time and rooms |
| Place a session | Onto an empty slot or the rooms; Space, Left or Right, Space | The session into the slot, or a new slot's form |
| Unschedule a session | Its slot onto the unscheduled ones | The slot without its session, in place |
| Reorder rooms | A room's name; Space, Left or Right, Space | The room's new column |

A scheduled session is part of its slot, and only an unscheduled one is carried, into an empty slot or onto the rooms. An empty slot dropped on the unscheduled ones changes nothing. A carried session or room leaves a dashed place, and a `popover` copy follows the pointer. Escape puts it back. A save refreshes the editor. A refused change opens its form with the reason.

## Forms

`Ui::FormBuilder` renders every control through its atom, such as `Ui::InputComponent`, and the molecules around it, inside the `Form` organism. It keeps Rails' conventions around the ui-sdk controls. A check box still sends its hidden unchecked value first, and a server error sets the `Field`'s `invalid` and fills its error.

```erb
<%= f.errors %>
<%= f.body do %>
  <%= f.field(:title, hint: t('.title_hint')) { f.text_field :title } %>
<% end %>
<%= f.actions do %>
  <%= f.submit %>
<% end %>
```

| Builder method | Renders |
|---|---|
| `body` | The `Form`'s body: fields one rhythm apart, in 1–3 columns |
| `field` | Label, control and hint in `Ui::FieldComponent` |
| `check_box_field` | A checkbox before its label |
| `image_field` | File input, the attached image at `variant:` and remove checkbox |
| `errors`, `actions` | `FormErrors`, and the `Form`'s actions |

Admin controllers set it as the default builder. A form outside them passes `builder: Ui::FormBuilder` ([ViewComponent known issues](https://viewcomponent.org/known_issues.html)).

## Previews

Every component, domain components included, has a Lookbook preview under `test/components/previews/`, mirroring its namespace. Previews build unsaved records, so they show the same page in development and in tests.

| Part of a preview | Shows in Lookbook |
|---|---|
| Comment above the class and each scenario | Notes: what it is for and where it is used |
| `@param` for each variant axis | Params that switch every value |
| `@display theme`, `@display max_width` | The theme and the width of its real container |
| Template with the parts inside their root | Slot content, which a preview's `render` drops |

A scenario shows combinations the app uses, and opens a state through the component's own argument. A shared part has a scenario in each theme.

### Files

| Item | Location |
|---|---|
| Component | `app/components/ui/button_component.rb` |
| Preview | `test/components/previews/ui/button_component_preview.rb` |
| Test | `test/components/ui/button_component_test.rb` |

Lookbook runs at `/lookbook` in development.

## Checks

`bin/ci` checks the rules that markup can break.

| Rule | Check |
|---|---|
| Every preview renders, with Notes and Params | `Ui::PreviewsTest` |
| One `h1` per page, no skipped level | `PageOutlineTest` |
| Colour from semantic tokens | Herb rule `design-system-palette-color` |
| No arbitrary values | Herb rule `design-system-arbitrary-value` |
| Roles only from ui-sdk parts | Herb rule `design-system-hand-rolled-role` |
| Only atoms style parts | Herb rule `design-system-layout-style`, RuboCop `DesignSystem/ElementLook` |
| Every look is a foundation role | Herb rule `design-system-foundation-role`, RuboCop `DesignSystem/FoundationRole` |
| Tokens and scale in Ruby strings | RuboCop `DesignSystem/UtilityClass` |
| Scripts style only through attributes and custom properties | ESLint `no-restricted-syntax` |
| Markup, ERB and accessibility | Herb's default rules |

The Herb rules and the cops read the roles from `theme.css`, and the atom list and the fixed scales from `config/design_system.json`. The catalogue, the theme and the checks thus name the same set. Herb lints `.erb` files and loads the project rules from `.herb/rules/` ([Herb linter](https://herb-tools.dev/projects/linter)). ESLint checks the scripts with `eslint.config.mjs`. `.herb.yml` turns off only the default rules that contradict Rails idioms, each with its reason.
