# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Setup and Dependencies
- `./bin/setup` - Complete setup script for development environment (also sets `core.hooksPath` to `.githooks`)
- `yarn install` - Install JavaScript dependencies
- **Requires**: libvips (ActiveStorage variants) for image processing

### Development Server
- `./bin/dev` - Start all development processes (Rails server, CSS/JS builders)
- Individual processes: `bin/rails server`, `yarn build:css --watch`, `yarn build --watch`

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
- `bin/ci` - Full local CI (setup, RuboCop, i18n-tasks, bundler-audit, Brakeman, Minitest); steps live in `config/ci.rb`
- `bundle exec rubocop -A` - Auto-fix Ruby style issues (run this first)
- `bundle exec rubocop` - Check Ruby style without fixing
- `bundle exec brakeman` - Security analysis
- `bundle exec i18n-tasks missing` - Translation keys the code uses but the locale files lack (config in `config/i18n-tasks.yml`); tests also raise on a missing translation
- **Git hooks** (`.githooks/`): pre-commit runs `git diff --cached --check` and RuboCop on staged files, commit-msg keeps the subject one line without a trailing period, pre-push runs `bin/ci`
- **Claude Code hooks**: `.claude/hooks/edit.sh` checks each edited file (RuboCop, its test); `.claude/hooks/stop.sh` runs `bin/ci` when the tree has changes
- **Coverage floors**: under `CI` the suite must reach 95% line and 85% branch coverage (`test/test_helper.rb`); a failed browser test leaves its screenshot and console log in `tmp/screenshots`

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
- Per-site models use `acts_as_tenant :site`, which requires a site; shared models (`AgendaTag`) have none. See `docs/multi-tenancy.md`

**File Uploads**:
- **ActiveStorage** only; `HasImageAttachment#has_one_image` declares each image with named variants from `ImageVariants`
- `<field>_url(variant)` serves the image or its default asset; `remove_<field>` purges it after commit

**Core Domain Models**:
- **Event Management**: `Agenda` → `Speaker` → `Room`/`AgendaTime` with multi-language support
- **Gaming Content**: `Game` with STI variants (`IndieSpace::Game`, `NightMarket::Game`)
- **Partnerships**: `Sponsor`/`SponsorLevel` hierarchy
- **CMS**: `News`, `Block`, `Slider`, `Plan` for dynamic content
- **Configuration**: `Site` with `SiteOption` for dynamic settings via `store_attribute`

### Technology Stack

- **Backend**: Rails 8.1 + Ruby 3.4 + PostgreSQL
- **Frontend**: Turbo + Stimulus + TailwindCSS 4.0 + esbuild
- **File Uploads**: ActiveStorage
- **Internationalization**: Mobility gem with zh-TW (default)/en locales, fallbacks enabled
- **Authentication**: Devise for admin users
- **View Layer**: ERB templates + ViewComponent
- **Functional patterns**: dry-monads, dry-rails for business logic
- **Feature Flags**: Flipper for feature toggles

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

### Admin Interface

Uses TailwindCSS 4.0 with ERB templates.

**Font Awesome 4.x**: Use `fa fa-*` class format (not `fas fa-*`). Reference https://fontawesome.com/v4/icons/

**Stimulus Controllers**: Register in `app/javascript/admin.js`, place in `app/assets/javascripts/controllers/`

**Sidebar Active State**: `admin_sidebar_treeview` helper auto-expands parent menus when child items are active

### TailwindCSS 4.0

- **Configuration**: `app/assets/stylesheets/theme.css` (CSS-based with `@theme` directive)
- **Build**: `yarn build:css` or watch with `yarn build:css --watch`
- **No tailwind.config.js**: TailwindCSS 4.0 uses CSS-based configuration

### Key Files

- `app/components/` - ViewComponent-based UI components (tests in `test/components/`, previews in `test/components/previews`, browsed at `/lookbook` in dev)
- `app/models/concerns/has_image_attachment.rb` - Image uploads, variants and removal
- `app/controllers/concerns/tenant_site.rb` - Domain-to-tenant resolution
- `docs/multi-tenancy.md` - How a request finds its site and what is scoped to it
- `docs/rich-text.md` - Action Text storage behind Mobility
- `docs/data-sharing.md` - Which per-site data should be shared across years

### Development Notes

- **Template preference**: Use ERB + ViewComponent for new features
- **Translations**: Use Mobility for content models, `HasTranslation` concern for language-scoped models
- **Admin text**: The admin is zh-TW only. Labels, table headers, titles and submit buttons come from `activerecord.models` / `activerecord.attributes` (`f.label :x`, `human_attribute_name`, `model_name.human`, `admin.shared.*`); give a page its own key only for text no model carries
- **Testing multi-tenancy**: the 'main' Site is the current tenant in every test. It comes from `test/fixtures/sites.yml`. The site list is tested on a host no site owns
- **Code style**: Run `bundle exec rubocop -A` to auto-fix before manual corrections
