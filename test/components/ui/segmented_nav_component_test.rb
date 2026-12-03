# frozen_string_literal: true

require "test_helper"

module Ui
  class SegmentedNavComponentTest < ViewComponent::TestCase
    test "names the navigation and marks the current view" do
      render_inline(SegmentedNavComponent.new(label: "Content locale")) do |nav|
        nav.with_item(href: "?locale=zh-TW", current: true) { "ZH-TW" }
        nav.with_item(href: "?locale=en") { "EN" }
      end

      assert_selector "nav[aria-label='Content locale'] a[aria-current=page].aria-current\\:bg-selected", text: "ZH-TW"
      assert_selector "nav a:not([aria-current]).focus-visible\\:ring-2", text: "EN"
    end
  end
end
