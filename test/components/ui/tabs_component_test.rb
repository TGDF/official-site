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

    test "names its list and selects the tab of the current route" do
      assert_selector "ui-tabs[value='/?day=1'] > div > ui-tabs-list[aria-label='日期']"
      assert_selector "ui-tabs-tab[value='/?day=1'] > a[data-selected][href='/?day=1']", text: "第一天"
      assert_selector "ui-tabs-tab[value='/?day=2'] > a:not([data-selected])[href='/?day=2']", text: "第二天"
    end

    test "renders only the selected tab's view, in its panel" do
      assert_selector "ui-tabs-panel[value='/?day=1']", text: "第一天的議程", count: 1
    end

    test "keeps the keyboard on the tabs across a followed link" do
      assert_selector "ui-tabs[data-controller=tabs][data-action='valuechange->tabs#follow']"
    end
  end
end
