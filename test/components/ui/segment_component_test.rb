# frozen_string_literal: true

require "test_helper"

module Ui
  class SegmentComponentTest < ViewComponent::TestCase
    test "renders a ui-sdk segmented control item with its value" do
      render_inline(SegmentComponent.new(value: "15")) { "15 分" }

      assert_selector "ui-segmented-control-item[value='15']:not([data-checked])", text: "15 分"
    end

    test "marks the checked option for its look before the upgrade" do
      render_inline(SegmentComponent.new(value: "30", checked: true)) { "30 分" }

      assert_selector "ui-segmented-control-item[data-checked].peer-not-data-visible\\:data-checked\\:bg-background", text: "30 分"
    end

    test "draws the registry's segment item" do
      render_inline(SegmentComponent.new(value: "15")) { "15 分" }

      assert_equal DesignSystem.registry.look(:segment, :item), page.find("ui-segmented-control-item")[:class]
    end
  end
end
