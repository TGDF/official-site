# frozen_string_literal: true

# Action Text's own table, with a locale column so Mobility can keep one rich text per
# locale (see docs/tenant/migrate_rich_text.md).
#
# Rows written through `has_rich_text` carry no locale, so the column stays nullable and
# the uniqueness index treats NULL as a value; one index then covers both kinds of row.
# NULLS NOT DISTINCT needs PostgreSQL 15 or later, and Rails drops it silently on older
# servers.
class CreateActionTextTables < ActiveRecord::Migration[8.1]
  def change
    create_table :action_text_rich_texts do |t|
      t.string     :name, null: false
      t.text       :body
      t.references :record, null: false, polymorphic: true, index: false
      t.string     :locale
      t.timestamps

      t.index %i[record_type record_id name locale],
              name: "index_action_text_rich_texts_uniqueness", unique: true, nulls_not_distinct: true
    end
  end
end
