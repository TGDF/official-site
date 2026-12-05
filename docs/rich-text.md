# Rich Text

Rich text is stored by Action Text and edited with Lexxy. Mobility keeps one Action Text row per locale, so translated fields fall back across locales like any other Mobility attribute.

```
Lexxy editor ──▶ Mobility (per locale) ──▶ action_text_rich_texts
```

## Rich Text Fields

Each field uses one of two Action Text forms, chosen by whether it is translated.

| Form | Fields |
|---|---|
| `translates :x, backend: …RichText` | `News#content`, `Speaker#description`, `Session#description`, `Plan#content`, `Sponsor#description`, `Game#description`, `Site#description`, `Site#indie_space_description` |
| `has_rich_text :x` | `Block#content`, `Site#cfp_description` |

Block keeps one row per language, and `cfp_description` is not translated, so both use plain `has_rich_text`.

## Storage Design

Mobility's key-value backend maps onto Action Text's own table, with one added `locale` column.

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

Each row is a stock `ActionText::RichText`, so attachments, rendering, `touch` and purge on destroy come from Action Text. One unique index on `record_type, record_id, name, locale` uses `nulls_not_distinct`, which needs PostgreSQL 15 or later.

## Backend Overrides

`RichTextBackend` (`lib/rich_text_backend.rb`) subclasses Mobility's key-value backend and overrides two extension points Mobility provides.

| Method | Override | Reason |
|---|---|---|
| `read` | Returns the locale's row, or nil; never builds one | Forms and blank checks match `has_rich_text`; dirty tracking saves no empty row |
| `define_after_destroy_callback` | Destroys only `RichText` rows | Mobility's own translation tables do not exist here |
| `setup` | Adds the `with_rich_text_translations` scope | A list loads every record's rows in one query |

## List Preloading

A list that renders rich text preloads its rows, so each record reads them without a query of its own. Each form has its own scope, and a nested association names the rows itself.

| Form | Top-level list | Nested list |
|---|---|---|
| `translates` | `News.with_rich_text_translations` | `includes(sessions: :rich_text_translations)` |
| `has_rich_text` | `Block.with_rich_text_content` | `includes(blocks: :rich_text_content)` |

Images inside rich text still load one by one, because Action Text finds each attachment by its signed id while rendering ([rails#36177](https://github.com/rails/rails/issues/36177)).

## Blank Content

A blank rich text falls back to the default locale. Blank follows `RichText#blank?`, which checks plain text.

| Value | Blank |
|---|---|
| `""` | Yes |
| Text | No |
| Attachment only | No |
| `<img>` only | Yes |

## Image Uploads

Lexxy uploads through Active Storage's direct upload protocol. The public endpoint is closed; an admin-only controller takes its place.

```
Lexxy ── POST /admin/direct_uploads ──▶ Admin::DirectUploadsController (a)
  │◀──────── signed blob + presigned URL ──┘
  └── PUT file ──▶ S3 bucket (b)
```

- (a) An admin session is required.
- (b) The bucket's CORS rule allows `PUT` only from the site origins.

Images inserted before Lexxy stay plain `<img src="/uploads/...">` tags served by the CDN.
