# frozen_string_literal: true

require "test_helper"

class LegacyRichTextTest < ActiveSupport::TestCase
  setup do
    @news = news(:published)
    @block = blocks(:night_market_text)
    @site = sites(:main)
    @sponsor = sponsors(:partner)

    News.where(id: @news.id).update_all(content: { "zh-TW" => "<p>中文</p>", "en" => "<p>English</p>" })
    Block.where(id: @block.id).update_all(content: "<p>區塊</p>")
    Site.where(id: @site.id).update_all(options: { "cfp_description" => "<p>徵稿</p>" })
    Sponsor.where(id: @sponsor.id).update_all(description: { "zh-TW" => "第一段\r\n\r\n第二段" })
    ActionText::RichText.delete_all
  end

  test "move copies each locale of a translated field" do
    LegacyRichText.move!

    assert_equal [ "<p>中文</p>", "<p>English</p>" ], [ read(@news, :content, :"zh-TW"), read(@news, :content, :en) ]
  end

  test "move copies a block" do
    LegacyRichText.move!

    assert_equal "<p>區塊</p>", read(@block, :content)
  end

  test "move copies the call for proposals description out of the site options" do
    LegacyRichText.move!

    assert_equal "<p>徵稿</p>", read(@site, :cfp_description)
  end

  test "move moves a plain text sponsor description as the paragraphs the page showed" do
    LegacyRichText.move!

    assert_equal ApplicationController.helpers.simple_format("第一段\n\n第二段"), read(@sponsor, :description, :"zh-TW")
  end

  test "move leaves nothing different behind" do
    LegacyRichText.move!

    assert_empty LegacyRichText.differences
  end

  test "move keeps a rich text edited after the move" do
    LegacyRichText.move!
    Mobility.with_locale(:"zh-TW") { News.find(@news.id).update!(content: "<p>已編輯</p>") }
    LegacyRichText.move!

    assert_equal "<p>已編輯</p>", read(@news, :content, :"zh-TW")
  end

  test "move writes nothing on a second run" do
    LegacyRichText.move!

    assert_equal 0, LegacyRichText.move!
  end

  test "a dry run writes nothing" do
    assert_no_difference -> { ActionText::RichText.count } do
      LegacyRichText.move!(dry_run: true)
    end
  end

  test "a dry run counts what it would write" do
    assert_equal LegacyRichText.entries.size, LegacyRichText.move!(dry_run: true)
  end

  test "a dry run leaves out rows that exist" do
    LegacyRichText.move!

    assert_equal 0, LegacyRichText.move!(dry_run: true)
  end

  test "reports a value whose rich text is missing" do
    record_ids = LegacyRichText.differences.map(&:record_id)

    assert_includes record_ids, @news.id
    assert_includes record_ids, @block.id
    assert_includes record_ids, @site.id
  end

  private

  def read(record, attribute, locale = nil)
    reloaded = record.class.find(record.id)
    value = locale ? Mobility.with_locale(locale) { reloaded.public_send(attribute) } : reloaded.public_send(attribute)
    value&.body&.to_html
  end
end
