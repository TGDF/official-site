# frozen_string_literal: true

require "test_helper"

module Ui
  class TabsComponentTest < ViewComponent::TestCase
    setup do
      render_inline(TabsComponent.new(label: "日期")) do |tabs|
        tabs.with_tab(href: "/?day=1", selected: true) { "第一天" }
        tabs.with_tab(href: "/?day=2") { "第二天" }
        "第一天的議程"
      end
    end

    test "names its list and marks the selected tab" do
      assert_selector "[role=tablist][aria-label='日期']"
      assert_selector "a[role=tab][aria-selected=true][href='/?day=1']", text: "第一天"
      assert_selector "a[role=tab][aria-selected=false][href='/?day=2']", text: "第二天"
    end

    test "lets only the selected tab take focus by Tab, leaving the rest to the arrow keys" do
      assert_selector "a[role=tab][aria-selected=true][tabindex='0']"
      assert_selector "a[role=tab][aria-selected=false][tabindex='-1']"
    end

    test "labels its panel by the selected tab, which every tab controls" do
      panel = page.find("[role=tabpanel]", text: "第一天的議程")
      selected = page.find("a[role=tab][aria-selected=true]")

      assert_equal selected[:id], panel["aria-labelledby"]
      assert_selector "a[role=tab][aria-controls='#{panel[:id]}']", count: 2
    end
  end
end
