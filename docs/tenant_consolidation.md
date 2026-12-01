# Tenant Consolidation

This document tracks the move from Apartment schemas to acts_as_tenant columns. It covers the work that remains; earlier steps live in the git history.

```
tenant schema per site ──▶ public schema, rows scoped by site_id
```

## Migration Status

Every content group lives in the public schema and every upload is on Active Storage.

| Stage | Status |
|---|---|
| Groups consolidated into public | ✅ 2026-11-26 |
| Rich text on Action Text ([runbook](tenant/migrate_rich_text.md)) | ✅ 2026-12-01 |
| CarrierWave retired, round A | ✅ 2026-12-01 |
| CarrierWave columns dropped, round B | ✅ code, deploy pending |
| Apartment removed, Phase 4 | ⏳ after round B |

## Remaining Order

Each stage waits for the one before it to be live in production.

1. Deploy round B on beta, then production.
2. Settle the Phase 4 decisions.
3. Remove Apartment in Phase 4.

The destructive steps avoid the annual event.

| Event | Dates |
|---|---|
| 2026 | 2026-07-15 ~ 2026-07-19 |
| 2027 | not set; freeze once set |

## Round A Result

Round A renamed every attachment from `<field>_attachment` to `<field>` and removed the consolidation tooling. Its gates passed on beta and production before the deploy.

| Gate | Beta | Production |
|---|---|---|
| `verify_consolidated_assets` | OK | OK |
| Files without an attachment | 1 Slider | 0 |
| Counts after the rename | unchanged | unchanged |

The beta Slider has a null `site_id`, so no site shows it.

## Round B Columns

Round B drops the CarrierWave columns from public and every tenant schema, and the models stop ignoring them. Round A ignored them first, so containers still running it insert no value into a dropped column.

| Model | Columns |
|---|---|
| Site | `logo`, `figure` |
| Slider | `image` |
| Sponsor | `logo` |
| Speaker | `avatar` |
| Game, News | `thumbnail` |

Each environment's non-empty values were exported before the drop and kept outside the repository: 153 on beta, 1,930 on production. Rolling back restores the columns empty.

## Phase 4

### Open Decisions

Both decisions change what Phase 4 keeps, so they come first.

| Topic | Fact | Choice |
|---|---|---|
| Flipper flags | read per tenant schema; only `preview` is used | exclude its models, or accept a reset |
| `site_id` | only boundary, unenforced | `NOT NULL`, unique `sites.domain` |

The Flipper cache key is not tenant-scoped, while its rows are. Removing Apartment leaves only the public flags.

### Call Sites

These places read `Apartment::Tenant.current` or call into the gem, and each needs its own replacement.

| Where | Replacement |
|---|---|
| `config/routes.rb` constraints | resolve from `request.host` |
| `TenantSite#current_site`, `tenant_site?` | resolve from the request site |
| `Site` create and destroy hooks | remove the schema calls |
| `config/sitemap.rb` | `ActsAsTenant.with_tenant` |
| `lib/tasks/upgrade/indie_space.rake` | `ActsAsTenant.with_tenant` |

Routing runs before any controller filter, so a constraint cannot read `ActsAsTenant.current_tenant`.

### Pre-Removal Checklist

Phase 4 drops the tenant schemas and the gem. Dropping the schemas deletes the only copy of the tenant data, so each check reads the data, not the configuration.

| Check | Evidence |
|---|---|
| `verify_consolidated_assets` | passed 2026-12-01, before its removal |
| Row counts | public matches every tenant schema |
| Schema switching | the application runs without it |
| RDS snapshot | identifier recorded |

### Removal Steps

Run the steps in order; the schema drop comes after the code no longer needs Apartment.

1. Replace every call site above.
2. Set the tenant from the request in `ApplicationController`.
3. Delete `config/initializers/apartment.rb` and `lib/middleware/full_host_elevators.rb`.
4. Rebuild the test harness on `ActsAsTenant.with_tenant`.
5. Drop the tenant schemas with an irreversible migration.
6. Drop the `partners`, `partner_types` and `attachments` tables left in public.
7. Run `bundle remove ros-apartment`.

```ruby
class ApplicationController < ActionController::Base
  set_current_tenant_through_filter
  before_action { set_current_tenant(Site.find_by(domain: request.host)) }
end
```

### Test Harness

`spec/support/apartment.rb` creates a `main` schema and switches into it before each example. Phase 4 replaces it with a `main` Site in public under `ActsAsTenant.with_tenant`. The planned Minitest migration touches the same helper, so the two coordinate.

| Today | After Phase 4 |
|---|---|
| `Apartment::Tenant.switch!` | `ActsAsTenant.current_tenant =` |
| schema per test site | row per test site |

### Post-Removal Verification

Each check below must hold before Phase 4 counts as done.

| Check | Expected |
|---|---|
| Boot | succeeds without Apartment |
| Queries | scoped by `acts_as_tenant` |
| `Apartment::` references | none |
| Test harness | creates no schema |
