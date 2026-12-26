# Data Sharing

Each year's data lives in public with its site, and only a few types serve every year. This document sorts the per-site tables by where their year comes from, as the basis for constraining `site_id`.

A table belongs to a year when it describes that year's venue or holds information only that year has.

| Belongs to a year by | Example |
|---|---|
| The year's venue | `rooms` |
| Information only that year has | `news`, `sponsor_levels`, `speakers` |
| Neither | `tags` |

## Relationships

The diagram shows how each table reaches its year.

```
                               ┌──────┐
                               │ Site │ one per year
                               └──┬───┘
   ┌───────────┬──────────┬───────┴──┬──────────────┬──────────────────────┐
   ▼           ▼          ▼          ▼              ▼                      ▼
┌──────┐    ┌──────┐ ┌─────────┐ ┌──────────────┐ ┌──────────────────────────┐
│ Day  │    │ Room │ │ Speaker │ │ SponsorLevel │ │ News Block Slider        │
└──┬───┘    └──┬───┘ └────┬────┘ └──────┬───────┘ │ MenuItem Plan Game       │
   │           │          │             │         │ SubEvent                 │
   ▼           ▼          │             ▼         └──────────────────────────┘
┌──────┐    ┌──────────┐  │        ┌─────────┐
│ Slot │───▶│ SlotRoom │  │        │ Sponsor │
└──┬───┘(a) └──────────┘  │        └─────────┘
   ▼                      │
┌─────────┐◀──────────────┘ (b)
│ Session │
└───┬─────┘
    ▼
┌────────────────┐    ┌─────┐
│ SessionTagging │───▶│ Tag │ (c)
└────────────────┘    └─────┘
```

- (a) A slot occupies rooms of the year's venue, so its rooms differ every year.
- (b) Speakers join sessions through `SessionSpeaker`; a session sits in at most one slot.
- (c) `Tag` has no `site_id`; one vocabulary serves every year.

## Classification

| Class | Tables | Year comes from |
|---|---|---|
| Year root | `days`, `rooms`, `speakers`, `sponsor_levels`, `news`, `blocks`, `sliders`, `menu_items`, `plans`, `games`, `sub_events` | its own `site_id` |
| Derivable | `slots`, `slot_rooms`, `sessions`, `session_speakers`, `session_taggings`, `sponsors` | its parent row |
| Shared | `tags` | none |

Speakers and sponsors stay per year even when the same person or organisation returns. Titles, backgrounds, logos and links change between years, so each year keeps what it published.

Derivable tables keep `site_id`. Admin reads them directly with `.all` and `.find`, so scoping through a join would let a missed condition reach another year.

## Copying Rows

Admin copies speakers and sponsors from another year, so a returning one is not typed again. The copy is a new row of the current year; editing it leaves the source year alone.

| Part | Copy holds |
|---|---|
| Translations, rich text, `order` | The source's values |
| Images | The source's blob, shared |
| Speaker slug | The source's slug |
| Sponsor level | A level of the current year |
| Session links | Nothing |

A blob is purged only when no year holds it. One invalid row, such as a slug the current year already uses, saves none of the batch.
