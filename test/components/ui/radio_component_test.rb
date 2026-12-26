# frozen_string_literal: true

require "test_helper"

module Ui
  class RadioComponentTest < ViewComponent::TestCase
    test "shows the checked radio before the script runs" do
      render_inline(RadioComponent.new(value: "open", checked: true))

      assert_selector "ui-radio[value=open][data-checked] ui-radio-indicator[data-checked]"
    end

    test "starts unchecked" do
      render_inline(RadioComponent.new(value: "closed"))

      assert_selector "ui-radio[value=closed]"
      assert_no_selector "[data-checked]"
    end

    test "draws the registry's radio, round with a dot in the primary colour" do
      render_inline(RadioComponent.new(value: "open", checked: true))

      assert_equal DesignSystem.registry.look(:radio), page.find("ui-radio")[:class]
      assert_selector "ui-radio.rounded-full.data-checked\\:border-primary.focus-visible\\:outline-foreground"
      assert_equal DesignSystem.registry.look(:radio, :indicator), page.find("ui-radio-indicator", visible: :all)[:class]
    end
  end
end
