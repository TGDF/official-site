# Data Sharing

Each year's data lives in public with its site, and only a few types serve every year. This document sorts the per-site tables by where their year comes from, as the basis for constraining `site_id`.

A table belongs to a year when it describes that year's venue or holds information only that year has.

| Belongs to a year by | Example |
|---|---|
| The year's venue | `rooms` |
| Information only that year has | `news`, `sponsor_levels`, `speakers` |
| Neither | `agenda_tags` |

## Relationships

The diagram shows how each table reaches its year.

```
                               ┌──────┐
                               │ Site │ one per year
                               └──┬───┘
   ┌───────────┬──────────┬───────┴──┬──────────────┬──────────────────────┐
   ▼           ▼          ▼          ▼              ▼                      ▼
┌─────────┐ ┌──────┐ ┌─────────┐ ┌──────────────┐ ┌──────────────────────────┐
│AgendaDay│ │ Room │ │ Speaker │ │ SponsorLevel │ │ News Block Slider        │
└────┬────┘ └──┬───┘ └────┬────┘ └──────┬───────┘ │ MenuItem Plan Game       │
     ▼         │          │             ▼         └──────────────────────────┘
┌──────────┐   │          │        ┌─────────┐
│AgendaTime│   │          │        │ Sponsor │
└────┬─────┘   │          │        └─────────┘
     ▼         │          │
┌────────┐◀────┘ (a)      │
│ Agenda │◀───────────────┘ (b)
└───┬────┘
    ▼
┌───────────────┐    ┌───────────┐
│AgendasTagging │───▶│ AgendaTag │ (c)
└───────────────┘    └───────────┘
```

- (a) A room is the year's venue, so it differs every year.
- (b) Speakers join agendas through `AgendasSpeaker`.
- (c) `AgendaTag` has no `site_id`; one vocabulary serves every year.

## Classification

| Class | Tables | Year comes from |
|---|---|---|
| Year root | `agenda_days`, `rooms`, `speakers`, `sponsor_levels`, `news`, `blocks`, `sliders`, `menu_items`, `plans`, `games` | its own `site_id` |
| Derivable | `agenda_times`, `agendas`, `agendas_speakers`, `agendas_taggings`, `sponsors` | its parent row |
| Shared | `agenda_tags` | none |

Speakers and sponsors stay per year even when the same person or organisation returns. Titles, backgrounds, logos and links change between years, so each year keeps what it published.

Derivable tables keep `site_id`. Admin reads them directly with `.all` and `.find`, so scoping through a join would let a missed condition reach another year.
