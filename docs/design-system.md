# Design System

The front site and the admin share one design system: one set of rules and one token vocabulary. Each piece of UI has a level, and the level decides where it lives and what it may style.

| Site part | Layouts | Theme |
|---|---|---|
| Front | `application`, `preview` | `front` |
| Admin | `admin`, `admin_login` | `admin` |

## Levels

A page is built from the top down; each level uses only the level below it.

```
┌────────────┐  composes  ┌───────────┐  composes  ┌─────────┐  reads  ┌───────┐
│ Layout (a) │───────────▶│ Component │───────────▶│ Element │────────▶│ Token │
└────────────┘            └───────────┘            └─────────┘         └───────┘
```

- (a) An ERB layout or view.

| Level | Built as | Holds |
|---|---|---|
| Token | `@theme` in `theme.css` | A named design value |
| Element | ViewComponent without slots | One part with its states |
| Component | ViewComponent with slots | Parts arranged into a unit |
| Layout | ERB layout or view | Components arranged on a page |

The levels follow [Atomic Design](https://atomicdesign.bradfrost.com/chapter-2/) for visuals and [ui-sdk](https://ui-sdk.dev/docs/core) for how parts fit together.

## Tokens

A token names a design decision by its role, so a year's key visual changes values without touching markup.

| Kind | Source | Example |
|---|---|---|
| Colour | Semantic token | `bg-primary`, `text-muted-foreground` |
| Spacing, size | Tailwind scale | `p-4`, `w-64` |
| Type | Tailwind scale | `text-sm`, `font-medium` |
| Radius, shadow | Tailwind scale | `rounded-md`, `shadow-sm` |

Colour names follow [shadcn/ui theming](https://ui.shadcn.com/docs/theming): a surface role and its `-foreground` pair, such as `primary` and `primary-foreground`. Markup never names a palette colour (`bg-blue-600`, `text-white`) or an arbitrary value (`w-[20px]`).

### Colour Roles

Each role has one use, following shadcn/ui, so the role a part needs is known before it is drawn. Two roles may share a value in a theme; markup still picks the role by its use.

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

Variants such as `primary-hover` and `destructive-muted-foreground` live in `theme.css` beside their role.

### Interaction States

A state changes a part through the role made for it, never through a role that means something else.

| State | Draws with | `Ui::States` |
|---|---|---|
| Hover | `accent`, or a role's `-hover` value on a filled part | `HOVER` |
| Current, selected | `selected` | `CURRENT`, `SELECTED` |
| Focus | `ring` | `FOCUS` |
| Disabled | Lowered opacity | `DISABLED` |
| Carried | The source fades; its copy is a `popover` surface | `CARRIED` |
| Moved, resized | The item lifts with a shadow | `MOVED` |
| Drop target | `accent` with a `primary` edge | `DROP_TARGET` |

### Themes

The front site and the admin each set their own value for every colour token.

```css
@theme inline {
  --color-primary: var(--theme-primary);
}

[data-theme="front"] { --theme-primary: var(--color-red-500); }
[data-theme="admin"] { --theme-primary: var(--color-blue-600); }
```

`@theme inline` resolves the variable where a utility is used, so one build serves both themes ([Tailwind colours](https://tailwindcss.com/docs/colors)). Each layout sets `data-theme` on `<body>`, which then takes the theme's `background` and `foreground`.

A theme adds a token when one of its colours has no role yet. The other theme then sets the same token, so both themes always define the same names.

## Elements

An Element renders one part: a button, a badge, an input. It owns that part's look in every state.

| Rule | Reason |
|---|---|
| General-purpose ones live in `app/components/ui/` as `Ui::<Name>Component` | One place to find every shared part |
| Takes no slots; may render other Elements | Its parts are fixed, so callers cannot rearrange them |
| Styles states from attributes: `aria-*`, `data-*`, `disabled` | State and look never disagree |
| Names every control: visible label or `aria-label` | Assistive technology can announce it |

States use Tailwind's attribute variants, such as `aria-selected:` and `data-open:`. A state Tailwind has no variant for gets a `@custom-variant` in `theme.css`. A `role` such as `menu`, `dialog` or `tablist` appears only inside an Element or Component that implements its keyboard pattern ([ui-sdk rules](https://unpkg.com/@ui-sdk/core/skills/ui-sdk/SKILL.md)).

### Element Kinds

The library covers each kind of part the two sites show.

| Kind | Elements |
|---|---|
| Text | `Heading`, `Text`, `Prose`, `Link`, `Badge`, `Icon` |
| Actions | `Button`, `NavItem`, `MenuItem`, `SidebarItem` |
| Form controls | `Input`, `Select`, `Checkbox`, `FileInput`, `Label`, `Hint` |
| Media | `Avatar`, `BrandMark`, `Image`, `ImagePreview`, `Separator` |
| Status | `Alert`, `FormErrors` |
| Frames | `Card`, `Band`, `Section`, `PageHeader`, `Topbar`, `Breadcrumb`, `Field`, `CheckField`, `FormBody`, `FormActions`, `RowActions`, `SidebarSection` |

A frame wraps the content it is given and has no named parts. It is an Element, like the plain wrapper in [ui-sdk's custom parts](https://ui-sdk.dev/docs/react/custom-parts).

### Variant Axes

Each argument that picks a look is one axis, backed by a constant named after it. Classes every value shares sit in `BASE`.

```ruby
BASE = "items-center justify-center gap-1 #{States::FOCUS} #{States::DISABLED}"
VARIANTS = { primary: "bg-primary text-primary-foreground", outline: "border border-input" }.freeze
SIZES = { sm: "inline-flex h-8 px-3 text-sm", md: "inline-flex h-9 px-4 text-sm" }.freeze
```

An axis sets only its own properties, so switching one axis never moves another. A look one site needs is a value of an axis, never a copy of another value's classes.

### Size and Spacing

A part's box comes from its content or its arguments, so it looks the same in any container.

| Part | Owns | Leaves to its parent |
|---|---|---|
| Element | Display, size, inner padding | Its outer margin |
| Frame | Gap between children, its padding, overflow | Where it sits |
| Image | Width and height of its variant | Scaling down in a narrow container |

A frame spaces its children with `gap` and renders an optional part only when it is there. A caller places a component with a margin passed in `class:`.

### States

`Ui::States` holds the classes each state draws, so every control shows it the same way.

| Constant | State | Set by |
|---|---|---|
| `FOCUS` | Keyboard focus | `:focus-visible` |
| `DISABLED` | Unavailable | `disabled` |
| `INVALID` | Failed validation | `aria-invalid`, from `field_error_proc` |
| `CURRENT` | The current page or item | `aria-current` |
| `HOVER` | Under the pointer | `:hover` |
| `SELECTED` | Picked up or chosen in a list | `aria-selected` |
| `CARRIED` | Carried to another list | `data-dragging`, `data-drag-preview` |
| `MOVED` | Following the pointer itself | `data-dragging`, `data-resizing` |
| `DROP_TARGET` | Where a drop would land | `data-active` |

A collapsed region is `hidden` or `inert`, so the keyboard skips it.

## Components

A Component arranges Elements and other Components through slots.

```ruby
class Ui::OutlineCardComponent < ViewComponent::Base
  renders_one :action
end
```

| Rule | Reason |
|---|---|
| Takes parts through slots, not HTML arguments | Rails escapes slot content ([ViewComponent](https://viewcomponent.org/best_practices.html)) |
| Styles its own frame, never a slot's inside | The slot's Element owns that |
| Variants come from uses that exist | A speculative variant is never used |

A Component has a root and named parts, as a ui-sdk component does ([parts and composition](https://ui-sdk.dev/docs/react/parts-and-composition)). The general-purpose Components, with the parts each one arranges:

| Kind | Components |
|---|---|
| Cards | `OutlineCard` (action) |
| Navigation | `Sidebar` (header, footer, `SidebarGroup` with `SidebarItem`s), `SegmentedNav` (items), `Tabs` (tabs, panel) |
| Menus | `DropdownMenu` (trigger, `MenuHeader`, `MenuItem`s, footer `MenuItem`s) |
| Tables | `Table` (`TableHeaderCell` columns; rows of `TableRow` and `TableCell`) |
| Forms | `ImageField` (remove), `SegmentedControl` (items) |
| Dialogs | `AlertDialog` (message, cancel, confirm), `Dialog` (title, actions, close, content) |

General-purpose Components live in `app/components/ui/`. A part that renders one domain record, such as `Agenda::SlotComponent`, lives in `app/components/` and draws itself from `Ui::` Elements, so every look has one owner. Like a Layout, it arranges and spaces them. A position computed from data, such as a slot's rows and columns in `Agenda::DayComponent`, goes in an inline `style`, since no class can name it. A script that computes one sets a custom property, such as `--row`, which a class like `row-(--row)` reads.

## Layouts

A Layout places Components on a page and holds no design decisions of its own. The same holds for a component outside `Ui::`.

| A Layout may | A Layout leaves to Components |
|---|---|
| Arrange: `flex`, `grid`, `gap-*` | Colour, border, radius, shadow |
| Space: `p-*`, `m-*`, `space-y-*`, `w-*` | Type style |
| Show one-off content | Markup repeated on two or more pages |

Markup repeated on two or more pages becomes a Component. The Herb rule `design-system-layout-style` and RuboCop `DesignSystem/ElementLook` keep type, colour, border, radius, shadow and `prose` classes out of `app/views` and the components outside `Ui::`. Removing a tag's default border, `border-0`, adds no look.

## Behaviour

A Stimulus controller adds behaviour to one Element or Component. It attaches to that component's root and sets or removes state attributes, so styles follow the state.

```erb
<div data-controller="dropdown" data-open>
```

| Bundle | Controllers |
|---|---|
| `app/javascript/application.js` | `app/javascript/controllers/` |
| `app/javascript/admin.js` | `app/assets/javascripts/controllers/` |

### Primitive Elements

A behaviour with its own state and keys, such as dragging, reordering or resizing, is a [ui-sdk primitive](https://ui-sdk.dev/docs/core) defined as custom elements in `app/assets/javascripts/elements/`. The server renders its root and parts as tags, and each upgraded part writes its `role`, `tabindex` and state attributes, with `data-slot="<primitive>-<part>"`.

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

The admin opens two kinds of dialog, each from its own controller.

| Dialog | Opened by | Closed by |
|---|---|---|
| `AlertDialog` | `confirm-dialog`, for a `confirm:` button | Cancel, confirm, Escape, outside click |
| `Dialog` | `dialog`, as its frame shows it | Close, cancel, Escape, outside click, a save |

The admin layout holds one `AlertDialog`. Its controller sets `Turbo.config.forms.confirm`, so every `confirm:` button asks through it instead of the browser's dialog. The confirm button takes the pressed button's accessible name.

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

`Ui::FormBuilder` renders every control through its Element, such as `Ui::InputComponent`, and the parts around it. The form, as a Layout, only spaces its errors, body and actions with `space-y-6`.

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
| `body` | Fields one rhythm apart in `Ui::FormBodyComponent`, in 1–3 columns |
| `field` | Label, control and hint in `Ui::FieldComponent` |
| `check_box_field` | A checkbox before its label |
| `image_field` | File input, the attached image at `variant:` and remove checkbox |
| `errors`, `actions` | `Ui::FormErrorsComponent`, `Ui::FormActionsComponent` |

Admin controllers set it as the default builder. A form outside them passes `builder: Ui::FormBuilder` ([ViewComponent known issues](https://viewcomponent.org/known_issues.html)).

## Previews

Every component, domain components included, has a Lookbook preview under `test/components/previews/`, mirroring its namespace. Previews build unsaved records, so they show the same page in development and in tests.

| Part of a preview | Shows in Lookbook |
|---|---|
| Comment above the class and each scenario | Notes: what it is for and where it is used |
| `@param` for each variant axis | Params that switch every value |
| `@display theme`, `@display max_width` | The theme and the width of its real container |
| Template with the parts inside their root | Slot content, which a preview's `render` drops |

A scenario shows combinations the app uses, and opens a state through the component's own argument.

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
| Roles only inside their Element | Herb rule `design-system-hand-rolled-role` |
| Only `Ui::` Elements style parts | Herb rule `design-system-layout-style`, RuboCop `DesignSystem/ElementLook` |
| Tokens and scale in Ruby strings | RuboCop `DesignSystem/UtilityClass` |
| Scripts style only through attributes and custom properties | ESLint `no-restricted-syntax` |
| Markup, ERB and accessibility | Herb's default rules |

Herb lints `.erb` files and loads the project rules from `.herb/rules/` ([Herb linter](https://herb-tools.dev/projects/linter)). ESLint checks the scripts with `eslint.config.mjs`. `.herb.yml` turns off only the default rules that contradict Rails idioms, each with its reason.
