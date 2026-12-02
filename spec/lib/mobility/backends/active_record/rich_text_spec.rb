# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Mobility::Backends::ActiveRecord::RichText do
  let(:model) do
    stub_const('RichTextNote', Class.new(ApplicationRecord) do
      self.table_name = 'plans'
      acts_as_tenant :site
      translates :content, backend: Mobility::Backends::ActiveRecord::RichText
    end)
  end

  let(:blob) do
    ActiveStorage::Blob.create_and_upload!(
      io: Rails.root.join('spec/support/brands/logos/TGDF.png').open, filename: 'TGDF.png', content_type: 'image/png'
    )
  end

  def attachment_html(blob)
    %(<action-text-attachment sgid="#{blob.attachable_sgid}"></action-text-attachment>)
  end

  def in_locale(locale, &) = Mobility.with_locale(locale, &)

  def locales_of(record) = ActionText::RichText.where(record:).pluck(:locale)

  def create_note(**contents)
    note = in_locale(:'zh-TW') { model.create!(content: contents.fetch(:'zh-TW')) }
    contents.except(:'zh-TW').each { |locale, html| in_locale(locale) { note.update!(content: html) } }
    note.reload
  end

  it 'keeps one rich text per locale' do
    note = create_note('zh-TW': '<p>中文</p>', en: '<p>English</p>')

    expect(locales_of(note)).to contain_exactly('zh-TW', 'en')
  end

  it 'reads the rich text of the current locale' do
    note = create_note('zh-TW': '<p>中文</p>', en: '<p>English</p>')

    expect(in_locale(:en) { note.content }).to have_attributes(class: ActionText::RichText, to_plain_text: 'English')
  end

  it 'stores rich texts in the public schema' do
    note = create_note('zh-TW': '<p>中文</p>')

    count = ActiveRecord::Base.connection.select_value(
      "SELECT count(*) FROM public.action_text_rich_texts WHERE record_id = #{note.id}"
    )
    expect(count).to eq(1)
  end

  it 'falls back to the default locale when a locale has no rich text' do
    note = create_note('zh-TW': '<p>中文</p>')

    expect(in_locale(:en) { note.content.to_plain_text }).to eq('中文')
  end

  it 'reads nil when no locale has a rich text' do
    note = model.create!

    expect(note.content).to be_nil
  end

  it 'persists no row for a locale that was only read' do
    note = create_note('zh-TW': '<p>中文</p>')
    in_locale(:en) { note.content(fallback: false) }
    note.save!

    expect(locales_of(note)).to eq([ 'zh-TW' ])
  end

  describe 'clearing a locale to an empty string' do
    let(:note) do
      create_note('zh-TW': '<p>中文</p>', en: '<p>English</p>').tap do |note|
        in_locale(:en) { note.update!(content: '') }
      end
    end

    it 'removes its rich text' do
      expect(locales_of(note)).to eq([ 'zh-TW' ])
    end

    it 'falls back to the default locale' do
      expect(in_locale(:en) { note.reload.content.to_plain_text }).to eq('中文')
    end
  end

  it 'keeps attachment-only content as the locale value' do
    note = create_note('zh-TW': '<p>中文</p>', en: attachment_html(blob))

    expect(in_locale(:en) { note.content.body.attachables }).to eq([ blob ])
  end

  it 'tracks uploaded images as embeds of their locale' do
    note = create_note('zh-TW': '<p>中文</p>', en: attachment_html(blob))

    embeds = ActionText::RichText.where(record: note).to_h { |rich_text| [ rich_text.locale, rich_text.embeds.map(&:blob) ] }
    expect(embeds).to eq('zh-TW' => [], 'en' => [ blob ])
  end

  describe 'destroying the record' do
    let(:note) { create_note('zh-TW': '<p>中文</p>', en: attachment_html(blob)) }
    let!(:rich_text_ids) { ActionText::RichText.where(record: note).ids }

    before { note.destroy! }

    it 'destroys every locale' do
      expect(ActionText::RichText.where(id: rich_text_ids)).to be_empty
    end

    it 'destroys their embeds' do
      expect(ActiveStorage::Attachment.where(record_type: 'ActionText::RichText', record_id: rich_text_ids)).to be_empty
    end
  end
end
