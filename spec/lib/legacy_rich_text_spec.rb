# frozen_string_literal: true

require 'rails_helper'

RSpec.describe(LegacyRichText) do
  let(:news) { create(:news) }
  let(:block) { create(:block) }
  let(:site) { Site.find_by(tenant_name: 'main') }
  let(:sponsor) { create(:sponsor) }

  before do
    News.where(id: news.id).update_all(content: { 'zh-TW' => '<p>中文</p>', 'en' => '<p>English</p>' })
    Block.where(id: block.id).update_all(content: '<p>區塊</p>')
    Site.where(id: site.id).update_all(options: { 'cfp_description' => '<p>徵稿</p>' })
    Sponsor.where(id: sponsor.id).update_all(description: { 'zh-TW' => "第一段\r\n\r\n第二段" })
    ActionText::RichText.delete_all
  end

  def read(record, attribute, locale = nil)
    reloaded = record.class.find(record.id)
    value = locale ? Mobility.with_locale(locale) { reloaded.public_send(attribute) } : reloaded.public_send(attribute)
    value&.body&.to_html
  end

  describe '.move!' do
    before { described_class.move! }

    it 'copies each locale of a translated field' do
      expect([ read(news, :content, :'zh-TW'), read(news, :content, :en) ]).to(eq([ '<p>中文</p>', '<p>English</p>' ]))
    end

    it 'copies a block' do
      expect(read(block, :content)).to(eq('<p>區塊</p>'))
    end

    it 'copies the call for proposals description out of the site options' do
      expect(read(site, :cfp_description)).to(eq('<p>徵稿</p>'))
    end

    it 'moves a plain text sponsor description as the paragraphs the page showed' do
      expect(read(sponsor, :description, :'zh-TW')).to(eq(ApplicationController.helpers.simple_format("第一段\n\n第二段")))
    end

    it 'leaves nothing different behind' do
      expect(described_class.differences).to(be_empty)
    end

    it 'keeps a rich text edited after the move' do
      Mobility.with_locale(:'zh-TW') { News.find(news.id).update!(content: '<p>已編輯</p>') }
      described_class.move!

      expect(read(news, :content, :'zh-TW')).to(eq('<p>已編輯</p>'))
    end

    it 'writes nothing on a second run' do
      expect(described_class.move!).to(eq(0))
    end
  end

  describe 'a dry run' do
    it 'writes nothing' do
      described_class.move!(dry_run: true)

      expect(ActionText::RichText.count).to(eq(0))
    end

    it 'counts what it would write' do
      expect(described_class.move!(dry_run: true)).to(eq(described_class.entries.size))
    end

    it 'leaves out rows that exist' do
      described_class.move!

      expect(described_class.move!(dry_run: true)).to(eq(0))
    end
  end

  it 'reports a value whose rich text is missing' do
    expect(described_class.differences.map(&:record_id)).to(include(news.id, block.id, site.id))
  end
end
