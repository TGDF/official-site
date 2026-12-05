# frozen_string_literal: true

require "test_helper"

module Ui
  class SectionComponentTest < ViewComponent::TestCase
    test "puts a centred section heading above the content" do
      render_inline(SectionComponent.new(title: "最新<span class=\"text-primary\">消息</span>", level: 2, id: "news")) { "List" }

      assert_equal look(:section), classes(page.find("section#news"))
      assert_equal look(:section, :heading_row), classes(page.find("section > div:has(> h2)"))
      assert_selector "h2.text-display span.text-primary", text: "消息"
      assert_text "List"
    end

    test "shows a figure across the page and its content in the page's container" do
      render_inline(SectionComponent.new(title: "關於", level: 2)) do |section|
        section.with_figure { "<img alt='Hall'>".html_safe }
        "Introduction"
      end

      assert_selector "section > div > img[alt=Hall] + div", text: "Introduction"
      assert_equal look(:section, :prose_body), classes(page.find("img + div"))
    end

    test "strips unsafe markup from the title" do
      render_inline(SectionComponent.new(title: "<script>x</script>News", level: 2))

      assert_no_selector "script"
    end

    private

    def look(*, **) = DesignSystem.registry.look(*, **).split.sort
    def classes(node) = node[:class].split.sort
  end
end
