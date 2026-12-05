# frozen_string_literal: true

require "test_helper"

module Ui
  class SegmentedControlComponentTest < ViewComponent::TestCase
    setup do
      render_inline(SegmentedControlComponent.new(label: "時間刻度", name: "scale")) do |control|
        control.with_item(value: 5) { "5 分" }
        control.with_item(value: 15, checked: true) { "15 分" }
      end
    end

    test "names its options and starts at the one given" do
      assert_selector "ui-segmented-control[aria-label='時間刻度'][name=scale][default-value='15']"
    end

    test "draws each option as a Segment on a muted track" do
      assert_selector "ui-segmented-control.bg-muted > ui-segmented-control-item[value='5']", text: "5 分"
      assert_selector "ui-segmented-control.bg-muted > ui-segmented-control-item[value='15']", text: "15 分"
    end

    test "draws the registry's segment track" do
      assert_equal DesignSystem.registry.look(:segment), page.find("ui-segmented-control")[:class]
    end

    test "leaves the checked mark to ui-sdk, so a refreshed page never marks two options" do
      assert_no_selector "[data-checked]"
    end
  end
end
