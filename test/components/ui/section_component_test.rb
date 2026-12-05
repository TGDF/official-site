# frozen_string_literal: true

require "test_helper"

module Ui
  class SectionComponentTest < ViewComponent::TestCase
    test "puts a centred section heading above the content" do
      render_inline(SectionComponent.new(title: "最新<span class=\"text-primary\">消息</span>", level: 2, id: "news")) { "List" }

      assert_selector "section#news div.text-center h2.text-display span.text-primary", text: "消息"
      assert_text "List"
    end

    test "sets its heading antialiased" do
      render_inline(SectionComponent.new(title: "About", level: 2))

      assert_selector "h2.antialiased"
    end

    test "strips unsafe markup from the title" do
      render_inline(SectionComponent.new(title: "<script>x</script>News", level: 2))

      assert_no_selector "script"
    end
  end
end
