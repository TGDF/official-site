# frozen_string_literal: true

require "test_helper"

module Ui
  class TabComponentTest < ViewComponent::TestCase
    test "links to its view" do
      render_inline(TabComponent.new(href: "/agenda?day=1")) { "Day 1" }

      assert_selector "a[href='/agenda?day=1']:not([data-selected])", text: "Day 1"
    end

    test "marks the selected tab with a two-pixel rule" do
      render_inline(TabComponent.new(href: "/agenda?day=2", selected: true)) { "Day 2" }

      assert_selector "a[data-selected].border-b-thick.data-selected\\:border-foreground", text: "Day 2"
    end

    test "keeps the attributes a Tabs gives it" do
      render_inline(TabComponent.new(href: "/", id: "tab-1", data: { turbo_frame: "panel" })) { "Day 1" }

      assert_selector "a#tab-1[data-turbo-frame=panel]"
    end

    test "draws the registry's tab" do
      render_inline(TabComponent.new(href: "/")) { "Day 1" }

      assert_equal DesignSystem.registry.look(:tab), page.find("a")[:class]
    end
  end
end
