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

    test "draws each option as a Segment on its track" do
      assert_selector "ui-segmented-control.bg-track > ui-segmented-control-item[value='5']", text: "5 分"
      assert_selector "ui-segmented-control.bg-track > ui-segmented-control-item[value='15']", text: "15 分"
    end

    test "draws the registry's segment track" do
      assert_equal DesignSystem.registry.look(:segment), page.find("ui-segmented-control")[:class]
    end

    test "draws its track and every option in its tone" do
      render_inline(SegmentedControlComponent.new(label: "會議室", name: "room", tone: :primary)) { |control| control.with_item(value: 1) { "R1" } }

      assert_equal DesignSystem.registry.look(:segment, tone: :primary), page.find("ui-segmented-control")[:class]
      assert_equal DesignSystem.registry.look(:segment, :indicator, tone: :primary), page.find("ui-segmented-control-indicator")[:class]
      assert_equal DesignSystem.registry.look(:segment, :item, tone: :primary), page.find("ui-segmented-control-item")[:class]
    end

    test "leaves the checked mark to ui-sdk, so a refreshed page never marks two options" do
      assert_no_selector "[data-checked]"
    end
  end
end
