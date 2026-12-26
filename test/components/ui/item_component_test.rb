# frozen_string_literal: true

require "test_helper"

module Ui
  class ItemComponentTest < ViewComponent::TestCase
    test "opens the record from anywhere on it, its corner parts included" do
      render_item(href: "/news/1", target: "_blank") { |item| item.with_label(tag: :time, datetime: "2026-07-15") { "7/15" } }

      assert_selector "article.relative time[datetime='2026-07-15']", text: "7/15"
      assert_selector "article h3 a[data-stretched][target=_blank].after\\:-top-4", text: "Title"
    end

    test "titles a record without a page in plain text" do
      render_item

      assert_selector "h3", text: "Title"
      assert_no_selector "a"
    end

    test "keeps the links of its description above its title's" do
      render_item(href: "/partner") { |item| item.with_description { tag.p("About") } }

      assert_selector "article > .prose.\\[\\&_a\\]\\:relative p", text: "About"
    end

    test "leaves what its title covers to the picture it lies over" do
      render_item({ overlap: true }, href: "/news/1")

      assert_selector "article:not(.relative) a[data-stretched]:not(.after\\:-top-4)"
    end

    test "sets a wide one's picture beside its text" do
      render_item({ wide: true }) { |item| item.with_media { "Logo" } }

      assert_selector "article.lg\\:grid > div.lg\\:row-span-2", text: "Logo"
    end

    private

    def render_item(options = {}, **title)
      render_inline(ItemComponent.new(**options)) do |item|
        yield item if block_given?
        item.title("Title", level: 3, **title)
      end
    end

    delegate :tag, to: :vc_test_view_context
  end
end
