# frozen_string_literal: true

require "test_helper"

module Mobility
  module Backends
    module ActiveRecord
      class RichTextTest < ActiveSupport::TestCase
        test "keeps one rich text per locale" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>", en: "<p>English</p>")

            assert_equal %w[en zh-TW], locales_of(note).sort
          end
        end

        test "reads the rich text of the current locale" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>", en: "<p>English</p>")
            content = in_locale(:en) { note.content }

            assert_instance_of ActionText::RichText, content
            assert_equal "English", content.to_plain_text
          end
        end

        test "stores rich texts in the public schema" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>")

            count = ::ActiveRecord::Base.connection.select_value(
              "SELECT count(*) FROM public.action_text_rich_texts WHERE record_id = #{note.id}"
            )
            assert_equal 1, count
          end
        end

        test "falls back to the default locale when a locale has no rich text" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>")

            assert_equal "中文", in_locale(:en) { note.content.to_plain_text }
          end
        end

        test "reads nil when no locale has a rich text" do
          with_note_model do
            note = @model.create!

            assert_nil note.content
          end
        end

        test "persists no row for a locale that was only read" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>")
            in_locale(:en) { note.content(fallback: false) }
            note.save!

            assert_equal [ "zh-TW" ], locales_of(note)
          end
        end

        test "clearing a locale to an empty string removes its rich text" do
          with_note_model do
            note = create_note_cleared_in_english

            assert_equal [ "zh-TW" ], locales_of(note)
          end
        end

        test "clearing a locale to an empty string falls back to the default locale" do
          with_note_model do
            note = create_note_cleared_in_english

            assert_equal "中文", in_locale(:en) { note.reload.content.to_plain_text }
          end
        end

        test "keeps attachment-only content as the locale value" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>", en: attachment_html(blob))

            assert_equal [ blob ], in_locale(:en) { note.content.body.attachables }
          end
        end

        test "tracks uploaded images as embeds of their locale" do
          with_note_model do
            note = create_note("zh-TW": "<p>中文</p>", en: attachment_html(blob))

            embeds = ActionText::RichText.where(record: note).to_h { |rich_text| [ rich_text.locale, rich_text.embeds.map(&:blob) ] }
            assert_equal({ "zh-TW" => [], "en" => [ blob ] }, embeds)
          end
        end

        test "destroying the record destroys every locale" do
          with_note_model do
            rich_text_ids = destroy_note_with_attachment

            assert_empty ActionText::RichText.where(id: rich_text_ids)
          end
        end

        test "destroying the record destroys their embeds" do
          with_note_model do
            rich_text_ids = destroy_note_with_attachment

            assert_empty ActiveStorage::Attachment.where(record_type: "ActionText::RichText", record_id: rich_text_ids)
          end
        end

        private

        def with_note_model
          model = Class.new(ApplicationRecord) do
            self.table_name = "plans"
            acts_as_tenant :site
            translates :content, backend: Mobility::Backends::ActiveRecord::RichText
          end

          stub_const(Object, :RichTextNote, model, exists: false) do
            @model = model
            yield
          end
        end

        def blob
          @blob ||= ActiveStorage::Blob.create_and_upload!(
            io: file_fixture("TGDF.png").open, filename: "TGDF.png", content_type: "image/png"
          )
        end

        def attachment_html(blob)
          %(<action-text-attachment sgid="#{blob.attachable_sgid}"></action-text-attachment>)
        end

        def in_locale(locale, &) = Mobility.with_locale(locale, &)

        def locales_of(record) = ActionText::RichText.where(record:).pluck(:locale)

        def create_note(**contents)
          note = in_locale(:"zh-TW") { @model.create!(content: contents.fetch(:"zh-TW")) }
          contents.except(:"zh-TW").each { |locale, html| in_locale(locale) { note.update!(content: html) } }
          note.reload
        end

        def create_note_cleared_in_english
          create_note("zh-TW": "<p>中文</p>", en: "<p>English</p>").tap do |note|
            in_locale(:en) { note.update!(content: "") }
          end
        end

        # Returns the ids of the rich texts the destroyed note had.
        def destroy_note_with_attachment
          note = create_note("zh-TW": "<p>中文</p>", en: attachment_html(blob))
          rich_text_ids = ActionText::RichText.where(record: note).ids
          note.destroy!
          rich_text_ids
        end
      end
    end
  end
end
