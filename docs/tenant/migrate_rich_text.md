# Migrate: Rich Text

Rich text moves from CKEditor HTML in Mobility JSONB columns to Action Text, edited with Lexxy. Action Text tracks each uploaded image as an attachment of its rich text. Uploads then stop landing in the CarrierWave `Attachment` model, which has since been removed with CarrierWave.

**Parent document:** [../tenant_consolidation.md](../tenant_consolidation.md)

**Status: ✅ Complete (2026-12-01).** Beta and production each ran the [environment run](#environment-run). Production copied 2,258 rich texts, and `rich_text:verify` printed `0 difference(s).` The document is kept as the record of how the move ran.

| Part | Before | After |
|---|---|---|
| Storage | JSONB column per field | `action_text_rich_texts` row per locale |
| Editor | CKEditor 5 | Lexxy |
| Uploads | `Image` via `/admin/images` | Active Storage direct upload |

## Rich Text Fields

Ten fields carry rich text, stored three ways today. Each way maps to one Action Text form.

| Storage today | Fields | Action Text form |
|---|---|---|
| Mobility JSONB | `News#content`, `Speaker#description`, `Agenda#description`, `Plan#content`, `Sponsor#description`, `Game#description`, `Site#description`, `Site#indie_space_description` | `translates :x, backend: …RichText` |
| `HasTranslation` row | `Block#content` | `has_rich_text :content` |
| Site options store | `Site#cfp_description` | `has_rich_text :cfp_description` |

Block keeps one row per language, and `cfp_description` was never translated, so both use plain `has_rich_text`.

## Storage Design

Mobility's key-value backend stores a translation as a row keyed by record, attribute, and locale. Its key, value, and owner columns are configurable, so it maps onto Action Text's own table.

```
News#content (Mobility RichText backend)
        │ read / write per locale
        ▼
action_text_rich_texts
  record_type, record_id ── belongs_to (record)
  name                    ── key (attribute)
  body                    ── value (HTML)
  locale                  ── added column
```

Each row is a stock `ActionText::RichText`, so attachment tracking, rendering, `touch`, and purge on destroy all come from Action Text itself.

## Backend Overrides

`Mobility::Backends::ActiveRecord::RichText` subclasses the key-value backend and overrides two methods. Both are extension points Mobility provides for this case.

| Method | Override | Reason |
|---|---|---|
| `read` | Returns the locale's `RichText` row, or nil | Forms, rendering, and blank checks then match stock `has_rich_text` |
| `read` | Never builds a row | Dirty tracking reads every locale while saving; a built row would be saved |
| `define_after_destroy_callback` | Destroys only `RichText` rows | The default also queries Mobility's own translation tables, which do not exist here |

Mobility made `define_after_destroy_callback` overridable for an Action Text backend ([mobility#528](https://github.com/shioyama/mobility/pull/528)).

## Blank Content

A blank rich text falls back to the default locale, the same way an empty JSONB value did. Blank follows `RichText#blank?`, which checks plain text.

| Value | Blank | Reason |
|---|---|---|
| `""` | Yes | Lexxy submits it for an empty editor |
| Text | No | Plain text present |
| Attachment only | No | Plain text shows its filename |
| `<img>` only | Yes | Legacy HTML image has no plain text |

## Schema Change

Stock `has_rich_text` rows carry no locale, so `locale` stays nullable. One unique index covers both kinds of row because NULL counts as a value.

```ruby
create_table :action_text_rich_texts do |t|
  t.string     :name, null: false
  t.text       :body
  t.references :record, null: false, polymorphic: true, index: false
  t.string     :locale
  t.timestamps

  t.index %i[record_type record_id name locale],
          name: "index_action_text_rich_texts_uniqueness",
          unique: true, nulls_not_distinct: true
end
```

`nulls_not_distinct` needs PostgreSQL 15 or later. Rails omits it silently on older servers.

## Editor Toolbar

Lexxy's toolbar is limited to what CKEditor offered. Configuration turns off code and file upload; a stylesheet hides the remaining extras by button name, as Lexxy's own CSS does. Wider formatting can be opened later as its own decision.

| CKEditor | Lexxy |
|---|---|
| Heading, bold, italic, link | Same |
| Lists, block quote, table | Same |
| Image upload | Image upload |
| Media embed | Not supported |

Media embed loses nothing visible: public pages already strip CKEditor's `<oembed>`.

## Direct Uploads

Lexxy uploads through Active Storage's direct upload protocol. The public endpoint stays closed; an admin-only controller takes its place.

```
Lexxy ── POST /admin/direct_uploads ──▶ Admin::DirectUploadsController
  │                                        (admin session required)
  │◀──────── signed blob + presigned URL ──┘
  └── PUT file ──▶ S3 bucket (CORS allows PUT from site origins)
```

Each bucket's CORS rule allows `PUT` only, from the site origins of its environment. An S3 origin string holds at most one `*`, so check each live origin with a preflight request.

## Legacy Content

Existing HTML moves as Action Text stores it. Images inserted by CKEditor stay plain `<img src="/uploads/...">` tags that the CDN serves, so they keep displaying without any file move.

| Content | This round | Later round |
|---|---|---|
| Legacy `<img>` | Kept as HTML | Convert to attachments |
| New uploads | Attachments | — |
| `Attachment` rows | Left in place | Removed with tenant schemas |

## Data Move

`LegacyRichText` copies every non-blank legacy value into a rich text row, as Action Text stores it: line endings normalized. Sponsor descriptions were shown through `simple_format`, mostly as plain text, so they move as those paragraphs. The old columns stay untouched, so switching back needs no data move.

| Task | Effect |
|---|---|
| `rich_text:move[true]` | Counts the rows it would write |
| `rich_text:move` | Writes missing rows; keeps rows that exist |
| `rich_text:verify` | Lists rows missing or different; exits 1 when any |

The move runs right after the switch deploy, so an edit made in the editor meanwhile is kept, and `verify` lists it as different.

## Environment Run

Each environment switches and moves in one sitting, beta first. Production's deploy waits for approval until beta checks out.

1. Allow `PUT` from the environment's site origins in its bucket CORS, then preflight each origin.
2. Take an RDS snapshot as the restore point.
3. Deploy the switch: pushing to main for beta, approving the deploy for production.
4. Run `rich_text:move[true]`, `rich_text:move`, then `rich_text:verify`.
5. Check one page per template and locale, and every page embedding an image. On beta, also check one edit, upload and cleared locale; production is only read, since an edit there changes live content.

## Recovery

The legacy columns stay untouched, so a failed switch rolls back by code alone.

| Where it stopped | What to do |
|---|---|
| move or verify failed | fix, run move again |
| Pages wrong after the move | revert the switch commit and deploy |
| Anything worse | restore step 2's snapshot |

## Rejected Options

Each option below solved part of the problem but moved work onto this codebase.

| Option | Reason rejected |
|---|---|
| HTML in JSONB, own embed tracking | Rebuilds attachment handling Action Text already has |
| `has_rich_text` per locale | Bypasses Mobility fallbacks and accessors |
| mobility-actiontext gem | Archived; its reader returns mixed types |
| Partial unique index | Two indexes where one suffices |
