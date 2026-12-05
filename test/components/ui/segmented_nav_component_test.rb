# frozen_string_literal: true

require "test_helper"

module Ui
  class SegmentedNavComponentTest < ViewComponent::TestCase
    test "renders Tabs for callers not yet moved" do
      render_inline(SegmentedNavComponent.new(label: "Content locale")) do |nav|
        nav.with_item(href: "?locale=zh-TW", current: true) { "ZH-TW" }
        nav.with_item(href: "?locale=en") { "EN" }
      end

      assert_selector "ui-tabs[value='?locale=zh-TW'] ui-tabs-list[aria-label='Content locale'] a[data-selected]", text: "ZH-TW"
      assert_no_selector "ui-tabs-panel"
    end
  end
end
