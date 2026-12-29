# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Setup and Dependencies
Setup needs libvips, which Active Storage uses to build image variants.

| Command | Does |
|---|---|
| `./bin/setup` | Installs gems and JavaScript packages, sets `core.hooksPath` to `.githooks` |
| `pnpm install` | Installs JavaScript packages with the pnpm version `package.json` pins |

`pnpm-workspace.yaml` keeps package install scripts off; esbuild and Tailwind ship their binaries as platform packages.

### Development Server
- `./bin/dev` - Start all development processes (Rails server, CSS/JS builders)
- Individual processes: `bin/rails server`, `pnpm build:css --watch`, `pnpm build --watch`

### Testing
Tests are Minitest under `test/`, Rails' default layout. Always run the suite after code changes.

| Kind | Directory | Base class |
|---|---|---|
| Model, library | `test/models`, `test/lib` | `ActiveSupport::TestCase` |
| Component | `test/components` | `ViewComponent::TestCase` |
| Request | `test/integration` | `ActionDispatch::IntegrationTest` |
| System | `test/system` | `ApplicationSystemTestCase` (rack_test) |
| System, browser | `test/system/*_with_javascript_test.rb` | `JavaScriptSystemTestCase` (headless Chrome) |

- `bin/rails test:all` - Run every test (`bin/rails test` skips system tests)
- `bin/rails test test/x_test.rb:42` - Run one file, or the test at line 42
- Shared steps live in `test/support/system/` (sign in, sidebar, table rows, forms)
- Fixtures in `test/fixtures` hold one named record of each kind, loaded into every test; data a test asserts on is created in the test

### Code Quality
`bin/ci` runs every check below plus the tests; its steps live in `config/ci.rb`.

| Command | Checks |
|---|---|
| `bundle exec rubocop -A` | Fixes Ruby style; run it before fixing by hand |
| `pnpm exec herb-lint` | ERB markup and the design system rules (`.herb.yml`) |
| `pnpm exec eslint` | Scripts style only through attributes and custom properties (`eslint.config.mjs`) |
| `bundle exec brakeman` | Security analysis |
| `bundle exec i18n-tasks missing` | Translation keys the locale files lack (`config/i18n-tasks.yml`) |
| `bundle exec i18n-tasks check-normalized` | Locale keys sorted as `i18n-tasks normalize` writes them |

Hooks run the same checks automatically.

| Hook | Runs |
|---|---|
| `.githooks` pre-commit | `git diff --cached --check`, RuboCop on staged files |
| `.githooks` commit-msg | One-line subject, no trailing period |
| `.githooks` pre-push | `bin/ci` |
| `.claude/hooks/edit.sh` | RuboCop and the edited file's test |
| `.claude/hooks/stop.sh` | `bin/ci` when the tree has changes |

Under `CI` the suite must reach 95% line and 85% branch coverage (`test/test_helper.rb`). A failed browser test leaves its screenshot and console log in `tmp/screenshots`, and a missing translation raises in tests.

### Database
- `bin/rails db:migrate` - Run migrations
- `bin/rails db:seed` - Seed database

## Architecture Overview

### Multi-Tenant SaaS Platform
Rails 8.1 application for conference/gaming event websites (TGDF - Taipei Game Developer Forum).

**Tenant System**:
- **acts_as_tenant gem**: Column-based isolation by `site_id`
- Each `Site` model represents a tenant with isolated data
- `TenantSite` sets the tenant from the `Site` whose `domain` matches `request.host`; a host without a site serves the site list in admin
- Per-site models use `acts_as_tenant :site`, which requires a site; shared models (`Tag`) have none. See `docs/multi-tenancy.md`

**File Uploads**:
- **ActiveStorage** only; `HasImageAttachment#has_one_image` declares each image with named variants from `ImageVariants`
- `<field>_url(variant)` serves the image or its default asset; `remove_<field>` purges it after commit

**Core Domain Models**:
- **Event Management**: `Day` → `Slot` → `Room`s, holding a `Session` with `Speaker`s
- **Gaming Content**: `Game` with STI variants (`IndieSpace::Game`, `NightMarket::Game`)
- **Partnerships**: `Sponsor`/`SponsorLevel` hierarchy
- **CMS**: `News`, `Block`, `Slider`, `Plan`, `SubEvent` (a year's events with dates and place) for dynamic content
- **Configuration**: `Site` with `SiteOption` for dynamic settings via `store_attribute`

### Technology Stack

Each layer has one library, so a new feature reaches for these first.

| Layer | Choice |
|---|---|
| Backend | Rails 8.1, Ruby 4.0, PostgreSQL |
| Frontend | Turbo, Stimulus, TailwindCSS 4.0, esbuild |
| File uploads | ActiveStorage |
| Internationalization | Mobility, zh-TW (default) and en, with fallbacks |
| Authentication | Devise, devise-webauthn passkeys for admin users; Doorkeeper for their agents |
| View layer | ERB templates and ViewComponent |
| Feature flags | Flipper |

### Key Patterns

**Multi-tenancy**: Models use `acts_as_tenant :site` - always verify tenant context when working with data

**i18n with Mobility**:
```ruby
class News < ApplicationRecord
  translates :title, :content  # Creates translation records per locale
end
```

**HasTranslation concern**: For models with language enum instead of Mobility:
```ruby
class Block < ApplicationRecord
  include HasTranslation
  enum :language, { 'zh-TW': "zh-TW", en: "en" }
end
```

**STI Pattern**: Game models use Single Table Inheritance (`IndieSpace::Game`, `NightMarket::Game`)

**Shared reads**: A page and its MCP tool read through the same named model scope. The scope preloads what their templates read and marks the records `strict_loading`. A lazy load it leaves out raises in development and test; production logs it and reports it to Sentry (`config/initializers/strict_loading.rb`).
```ruby
Speaker.with_session_details.friendly.find(params[:id])  # SpeakersController#show and SpeakersTool#get
```

### Admin Interface
The admin and the front site are built from one design system (`docs/design-system.md`): `Ui::` components in `app/components/ui/`, semantic colour tokens, and `Ui::FormBuilder` for forms. The admin has two levels of access.

| Topic | Rule |
|---|---|
| Markup | A hand-written class is layout only; looks are named in `config/design_system.json` and reached through `look(...)` (`docs/design-system.md`); Herb and RuboCop check it in `bin/ci` |
| Icons | Lucide through `Ui::IconComponent` ([icons](https://lucide.dev/icons)), drawn as inline SVG by `lucide-rails` |
| Stimulus | Register in `app/javascript/admin.js`, place in `app/assets/javascripts/controllers/` |
| Primitives | ui-sdk custom elements in `app/assets/javascripts/elements/`, imported by `admin.js` (`docs/design-system.md`) |
| Sidebar | `admin_sidebar_treeview` expands the menu of an active item |
| Access | Only super admins reach administrators, sites and Flipper (`require_super_admin!`) |
| Accounts | Deactivated, never deleted; `rake 'admin:promote[EMAIL]'` makes a super admin |
| Sign-in | Passkeys only, on the default domain; `rake 'admin:create[EMAIL]'` / `'admin:enroll[EMAIL]'` mail and print an enrollment link (`docs/admin-sign-in.md`) |

### TailwindCSS 4.0
TailwindCSS 4.0 is configured in CSS, so there is no `tailwind.config.js`.

| Item | Where |
|---|---|
| Tokens | `app/assets/stylesheets/theme.css` (tokens only, a palette per `data-theme`) |
| Looks | `config/design_system.json`, which Tailwind scans as a source |
| Build | `pnpm build:css`, or `pnpm build:css --watch` |

### Key Files

- `app/components/` - ViewComponent-based UI components (tests in `test/components/`, previews in `test/components/previews`, browsed at `/lookbook` in dev)
- `app/models/concerns/has_image_attachment.rb` - Image uploads, variants and removal
- `app/controllers/concerns/tenant_site.rb` - Domain-to-tenant resolution
- `docs/multi-tenancy.md` - How a request finds its site, what is scoped to it and which sections it opens
- `docs/rich-text.md` - Action Text storage behind Mobility
- `docs/design-system.md` - Levels, tokens, themes and the checks every view follows
- `docs/data-sharing.md` - Which per-site data should be shared across years
- `docs/admin-sign-in.md` - Passkey sign-in, enrollment links and the passkey check
- `docs/mcp.md` - Markdown pages, the public MCP endpoint (`app/tools`) that agents read, and the admin one they sign in to

### Development Notes

- **Template preference**: Use ERB + ViewComponent for new features
- **Translations**: Use Mobility for content models, `HasTranslation` concern for language-scoped models
- **Admin text**: The admin is zh-TW only. Labels, table headers, titles and submit buttons come from `activerecord.models` / `activerecord.attributes` (`f.label :x`, `human_attribute_name`, `model_name.human`, `admin.shared.*`); give a page its own key only for text no model carries
- **Testing multi-tenancy**: the 'main' Site is the current tenant in every test. It comes from `test/fixtures/sites.yml`. The site list is tested on a host no site owns
- **Code style**: Run `bundle exec rubocop -A` to auto-fix before manual corrections
