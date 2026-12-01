# frozen_string_literal: true

# Copies rich text HTML from the columns it lived in before Action Text into
# action_text_rich_texts, as Action Text stores it, so every page shows what it showed
# before. The old columns are left untouched as the way back. See
# docs/tenant/migrate_rich_text.md.
module LegacyRichText
  # Mobility JSONB columns, one HTML value per locale.
  TRANSLATED = {
    "News" => %w[content],
    "Speaker" => %w[description],
    "Agenda" => %w[description],
    "Plan" => %w[content],
    "Sponsor" => %w[description],
    "Game" => %w[description],
    "Site" => %w[description indie_space_description]
  }.freeze

  # Shown through simple_format, mostly as plain text: they move as the paragraphs shown.
  FORMATTED = %w[Sponsor].freeze

  Entry = Data.define(:record_type, :record_id, :name, :locale, :body)

  class << self
    # Every non-blank legacy value, as the rich text row it becomes.
    def entries
      ActsAsTenant.without_tenant { translated_entries + block_entries + cfp_entries }
    end

    # Writes every entry that has no rich text row yet and returns how many it wrote. A row
    # that exists is kept: once the models read rich text, an edit made there is newer than
    # the legacy column.
    def move!(dry_run: false)
      rows = entries
      return rows.size - existing(rows).size if dry_run
      return 0 if rows.empty?

      ActionText::RichText.insert_all(rows.map(&:to_h), unique_by: :index_action_text_rich_texts_uniqueness).length
    end

    # Entries whose rich text row is missing or holds different HTML.
    def differences
      # The body as stored, before Action Text parses it, so the comparison is byte for byte.
      stored = ActionText::RichText.pluck(:record_type, :record_id, :name, :locale, Arel.sql("body AS stored_body"))
                                   .to_h { |*key, body| [ key, body ] }
      entries.reject { |entry| stored[[ entry.record_type, entry.record_id, entry.name, entry.locale ]] == entry.body }
    end

    private

    def existing(rows)
      keys = ActionText::RichText.pluck(:record_type, :record_id, :name, :locale).to_set
      rows.select { |entry| keys.include?([ entry.record_type, entry.record_id, entry.name, entry.locale ]) }
    end

    # The HTML as Action Text writes it (its serializer normalizes line endings), so the
    # comparison in #differences holds byte for byte.
    def stored_form(model_name, html)
      html = ApplicationController.helpers.simple_format(html) if FORMATTED.include?(model_name)
      ActionText::Content.new(html).to_html
    end

    def translated_entries
      TRANSLATED.flat_map do |model_name, attributes|
        model = model_name.constantize
        attributes.flat_map do |attribute|
          model.unscoped.pluck(:id, attribute).flat_map do |id, values|
            (values || {}).filter_map do |locale, html|
              Entry.new(model.polymorphic_name, id, attribute, locale, stored_form(model_name, html)) if html.present?
            end
          end
        end
      end
    end

    def block_entries
      Block.unscoped.pluck(:id, :content).filter_map do |id, html|
        Entry.new(Block.polymorphic_name, id, "content", nil, stored_form("Block", html)) if html.present?
      end
    end

    def cfp_entries
      Site.unscoped.pluck(:id, :options).filter_map do |id, options|
        html = options&.fetch("cfp_description", nil)
        Entry.new(Site.polymorphic_name, id, "cfp_description", nil, stored_form("Site", html)) if html.present?
      end
    end
  end
end
