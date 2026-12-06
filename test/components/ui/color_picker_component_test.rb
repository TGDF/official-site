# frozen_string_literal: true

require "test_helper"

module Ui
  class ColorPickerComponentTest < ViewComponent::TestCase
    test "submits the attribute's colour in OKLCH within the P3 gamut" do
      render_inline(ColorPickerComponent.new(object_name: :site, method: :theme_brand, value: "oklch(63.7% 0.237 25.331)"))

      assert_selector "ui-color-picker[name='site[theme_brand]'][default-value='oklch(63.7% 0.237 25.331)'][space=oklch][gamut=p3]"
    end

    test "types the colour in an input with the attribute's id, drawn like an input" do
      render_inline(ColorPickerComponent.new(object_name: :site, method: :theme_brand, value: "#fff"))

      input = page.find("ui-color-picker-input > input#site_theme_brand[type=text]")[:class].split

      assert_empty registry.look(:input, kind: :line).split - input
    end

    test "opens an area and a hue slider from a named swatch, in a floating card" do
      render_inline(ColorPickerComponent.new(object_name: :site, method: :theme_brand, value: "#fff"))

      assert_selector "ui-popover-trigger > button[type=button][aria-label=選擇顏色] > ui-color-picker-swatch"
      assert_selector "ui-popover-content ui-color-picker-area ui-color-picker-area-canvas", visible: :all
      assert_selector "ui-popover-content ui-color-picker-slider[channel=hue]", visible: :all
      assert_empty registry.look(:card, variant: :floating).split - page.find("ui-popover-content", visible: :all)[:class].split
    end

    private

    def registry = DesignSystem.registry
  end
end
