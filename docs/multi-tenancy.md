# Multi-Tenancy

Each year's event is one `Site`, and every site shares the public schema. A request finds its site by host, and `acts_as_tenant` scopes each query to that site through a `site_id` column.

```
request.host ──▶ Site (domain) ──▶ ActsAsTenant.current_tenant ──▶ WHERE site_id = ?
```

## Site Resolution

`TenantSite` looks up the site whose `domain` equals `request.host` and sets it as the current tenant. Routing runs before any controller filter, so route constraints call `Site.exists?(domain:)` themselves.

| Host | Public pages | Admin |
|---|---|---|
| Owned by a site | that site | that site's content and options |
| Owned by no site | 404 | site list only |

On a host without a site, admin site content redirects to the dashboard.

## Site Sections

An administrator sets what the public sees of each section of a year on the admin's 開放狀態 page. Each section keeps one status in the option `<section>_status`, so sections combine freely, while one section is always in one state. `Site::SECTION_STATUSES` lists what each may take.

| Status | Public sees | Taken by |
|---|---|---|
| `closed` | Nothing: a 404, an MCP error, no menu entry | Every section but `home` |
| `call_for_submissions` | The form for proposals or indie games | `home`, `agenda`, `indie_spaces` |
| `to_be_announced` | A page saying so, as before there is any content | `agenda`, `speakers` |
| `open` | Its content | Every section |

A new year has its home page open and every other section closed. `code_of_conduct` is always open.

| `Site` asks | True while | Used by |
|---|---|---|
| `open?(section)` | It is not `closed` | Navigation, pages, Markdown, MCP tools, sitemap |
| `calls_for_submissions?(section)` | It takes entries in place of its content | The home, agenda and indie space pages |
| `announced?(section)` | Its content may show | Pages naming another section's content |

Two sections name each other's content. The agenda keeps speakers back until they are announced, and a speaker's page keeps session times back until the agenda is.

## Error Pages

A visitor who meets a 404 on a year's site stays in that year: the page keeps its colours, key visual and menu. `ErrorPages` answers an address no route knows, and `ApplicationController#not_found` answers a closed section or a missing record. Every other error gets a static page in `public/`, which stands when the application does not.

| Request | Answer |
|---|---|
| 404 on a year's public pages | `errors/not_found`, in the language of the path |
| 404 in the admin, or on a host without a site | `public/404.html` |
| 404 for a closed section or missing record in another format | `public/404.html` |
| 400, 422, 500 | The static page of that status, in both languages |

## Tenant Scope

Models that belong to one year declare `acts_as_tenant :site`, so their queries and new rows take the current site. The association is required, so a row without a site fails validation.

| Kind | Models |
|---|---|
| Per site, agenda | Day, Room, Session, SessionSpeaker, SessionTagging, Slot, SlotRoom, Speaker |
| Per site, content | Block, Game, MenuItem, News, Plan, Slider, Sponsor, SponsorLevel, SubEvent |
| Shared | AdminUser, Site, Tag |

`Tag` is one vocabulary for every year, so no tenant scope may hide it. Which other models should be shared is analysed in [data-sharing.md](data-sharing.md).

## Uniqueness Rules

Uniqueness follows the table's tenancy. A per-site value is unique within its site, and a shared value is unique everywhere.

| Value | Scope | Enforced by |
|---|---|---|
| `sites.domain` | global | unique index, validation |
| `news.slug`, `speakers.slug` | per site | `(site_id, slug)` unique index, `validates_uniqueness_to_tenant` |

## Site Constraints

Every per-site table requires `site_id` and references `sites` with a cascading foreign key. A row cannot point at a missing site, and deleting a site removes its year in the database.

| Site deletion | Result |
|---|---|
| Per-site rows | deleted by the cascade |
| Their images and rich texts | kept; the cascade runs no Rails callbacks |
| Shared rows (`tags`) | untouched |

Sites are rarely deleted, so their leftover files are cleaned up separately when needed.
