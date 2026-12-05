# frozen_string_literal: true

require "test_helper"

module Ui
  class SeparatorComponentTest < ViewComponent::TestCase
    test "draws a rule with the caller's spacing" do
      render_inline(SeparatorComponent.new(class: "my-4"))

      assert_selector "hr.my-4"
    end

    test "rules across in the border colour by default" do
      render_inline(SeparatorComponent.new)

      assert_selector "hr.border-border:not([aria-orientation])"
    end

    test "rules on the primary band in its foreground colour" do
      render_inline(SeparatorComponent.new(variant: :inverse))

      assert_selector "hr.border-primary-foreground:not(.border-border)"
    end

    test "draws the old plain rule as a solid one" do
      render_inline(SeparatorComponent.new(variant: :plain))

      assert_selector "hr.border-border:not(.border-dashed)"
    end

    test "rules down in the border colour and says so" do
      render_inline(SeparatorComponent.new(variant: :dashed, orientation: :vertical))

      assert_selector "hr.border-dashed.border-border.border-l[aria-orientation=vertical]"
    end
  end
end
