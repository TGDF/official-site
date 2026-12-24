# frozen_string_literal: true

require "test_helper"

module Ui
  class SectionComponentTest < ViewComponent::TestCase
    test "puts a centred section heading above the content, its highlight in the primary tone" do
      render_inline(SectionComponent.new(title: "最新消息", highlight: "消息", level: 2, id: "news")) { "List" }

      assert_equal look(:section), classes(page.find("section#news"))
      assert_equal look(:section, :heading_row), classes(page.find("section > div:has(> h2)"))
      assert_equal "最新消息", page.find("h2.text-heading-md").text
      assert_equal look(:text, tone: :primary), classes(page.find("h2 span", text: "消息"))
      assert_text "List"
    end

    test "shows the title plainly when the highlight is not in it" do
      render_inline(SectionComponent.new(title: "最新消息", highlight: "新聞", level: 2))

      assert_selector "h2", text: "最新消息"
      assert_no_selector "h2 span"
    end

    test "shows a figure across the page and its content in the page's container" do
      render_inline(SectionComponent.new(title: "關於", level: 2)) do |section|
        section.with_figure { "<img alt='Hall'>".html_safe }
        "Introduction"
      end

      assert_selector "section > div > img[alt=Hall] + div", text: "Introduction"
      assert_equal look(:section, :prose_body), classes(page.find("img + div"))
    end

    test "shows markup in the title as text" do
      render_inline(SectionComponent.new(title: "<b>x</b>News", level: 2))

      assert_no_selector "h2 b"
      assert_selector "h2", text: "<b>x</b>News"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
