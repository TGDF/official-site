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
| CarrierWave columns dropped, round B | ✅ 2026-12-01 |
| Apartment out of the code, Phase 4 | ✅ 2026-12-02 |
| Tenant schemas and gem dropped, Phase 4 | ⏳ next |

## Remaining Order

Each stage waits for the one before it to be live in production.

1. Ship the code that no longer needs Apartment.
2. Drop the tenant schemas and the gem in a later deploy.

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

### Decisions

These choices were settled on 2026-12-02 and shape every step below.

| # | Topic | Choice |
|---|---|---|
| D1 | Flipper flags | accept the reset; flags become site-wide |
| D2 | Site boundary | unique `sites.domain` now; `site_id` `NOT NULL` and FK later |
| D3 | `sites.tenant_name` | keep; decide later |
| D4 | Schema backup | RDS snapshot plus `pg_dump` of every schema |
| D5 | Deploy split | code first, schema drop in a later deploy |
| D6 | `upgrade/indie_space.rake` | delete; it already ran |

Flipper rows live in each tenant schema, while its cache key is shared. Only `preview` is read, so the reset loses nothing today. A follow-up checks which features need a per-site toggle.

`site_id` stays the only boundary with nothing enforcing it. Rows with a null `site_id` must be handled before `NOT NULL` can land.

### Call Sites

These places read `Apartment::Tenant.current` or call into the gem, and each needs its own replacement.

| Where | Replacement |
|---|---|
| `config/routes.rb` constraints | resolve from `request.host` |
| `TenantSite#current_site`, `tenant_site?` | read `current_tenant` |
| `ApplicationController#track_current_site` | drop the Apartment part |
| `Site` create and destroy hooks | remove the schema calls |
| `config/sitemap.rb` | `ActsAsTenant.with_tenant` |
| `lib/tasks/upgrade/indie_space.rake` | delete (D6) |

Routing runs before any controller filter, so a constraint cannot read `ActsAsTenant.current_tenant`. `TenantSite` already sets the tenant from `request.host`, so requests need no new filter.

The sitemap switches schema but never sets the tenant. Since news moved, each site's sitemap likely lists every site's news; `with_tenant` scopes it again.

### Test Harness

`spec/support/apartment.rb` and `features/support/apartment.rb` create a `main` schema and switch into it before each example. Phase 4 replaces them with a `main` Site in public under `ActsAsTenant.with_tenant`. The planned Minitest migration touches the same helpers, so the two coordinate.

| Today | After Phase 4 |
|---|---|
| `Apartment::Tenant.switch!` | `ActsAsTenant.current_tenant =` |
| schema per test site | row per test site |
| `@apartment` feature tag | removed; no hook reads it |

### Code Deploy

The first deploy removes every use of Apartment but keeps the gem and the tenant schemas (D5). The schemas stay untouched as a fallback until the schema deploy.

1. Replace every call site above.
2. Confirm no two sites share a domain.
3. Add a unique index on `sites.domain`.
4. Delete `config/initializers/apartment.rb` and `lib/middleware/full_host_elevators.rb`.
5. Rebuild the test harness on `ActsAsTenant.with_tenant`.

### Pre-Removal Checklist

Dropping the schemas leaves the backup as the only copy of the tenant data, so each check reads the data, not the configuration. The backup holds a `pg_dump` of every tenant schema and of the three legacy tables.

| Check | Evidence |
|---|---|
| `verify_consolidated_assets` | passed 2026-12-01, before its removal |
| Row counts | verified per group as it moved, 2026-11-26 |
| Code deploy | live on beta and production 2026-12-02 |
| RDS snapshot | identifier recorded |
| Backup restores | local restore matches sha256 and every row count |

### Schema Deploy

The second deploy is irreversible, so it runs on beta before production.

1. Pass the pre-removal checklist for both environments before pushing.
2. Run `bundle remove ros-apartment` and drop `APARTMENT_DISABLE_INIT` from the `Dockerfile`.
3. Drop the schemas named by `sites.tenant_name` with an irreversible migration.
4. Drop the `partners`, `partner_types` and `attachments` tables left in public.

### Post-Removal Verification

Each check below must hold before Phase 4 counts as done.

| Check | Expected |
|---|---|
| Boot | succeeds without Apartment |
| Queries | scoped by `acts_as_tenant` |
| `Apartment::` references | none |
| Test harness | creates no schema |
