# frozen_string_literal: true

require "test_helper"

module Ui
  class SectionComponentTest < ViewComponent::TestCase
    test "puts its header above the content" do
      render_inline(SectionComponent.new(title: "最新消息", level: 2, id: "news")) { "List" }

      assert_equal look(:section), classes(page.find("section#news"))
      assert_equal look(:section, :heading_row), classes(page.find("section > div:first-child"))
      assert_selector "section h2", text: "最新消息"
      assert_text "List"
    end

    test "shows a figure behind a panel holding its title and content" do
      render_inline(SectionComponent.new(title: "關於", level: 2)) do |section|
        section.with_figure { "<img alt='Hall'>".html_safe }
        "Introduction"
      end

      assert_equal look(:section, :figure), classes(page.find("section > div > div:has(img[alt=Hall])"))
      panel = page.find("section > div > div:last-child > div")
      assert_equal "關於", panel.find("h2").text.strip
      assert_includes panel.text, "Introduction"
    end

    test "shows markup in the title as text" do
      render_inline(SectionComponent.new(title: "<b>x</b>News", level: 2))

      assert_no_selector "h2 b"
      assert_selector "h2", text: "<b>x</b>News"
    end

    test "sets a split section's title beside its text, which stands alone without a title" do
      render_inline(SectionComponent.new(title: "守則內容", layout: :split)) { "請遵守" }

      assert_selector "section > div:has(h2) + div", text: "請遵守"

      render_inline(SectionComponent.new(layout: :split)) { "請遵守" }

      assert_no_selector "h2"
      assert_selector "section > div", text: "請遵守"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
