# frozen_string_literal: true

require "test_helper"

module Ui
  class SeparatorComponentTest < ViewComponent::TestCase
    test "rules across in the border colour by default" do
      render_inline(SeparatorComponent.new)

      assert_equal look(:separator), page.find("hr")[:class]
      assert_selector "hr.border-border:not([aria-orientation])"
    end

    test "marks a line of text in the secondary colour" do
      render_inline(SeparatorComponent.new(tone: :secondary, orientation: :vertical))

      assert_selector "hr.border-secondary.border-l-thick:not(.border-l-thin)"
    end

    test "rules down in the border colour and says so" do
      render_inline(SeparatorComponent.new(variant: :dashed, orientation: :vertical))

      assert_selector "hr.border-dashed.border-border.border-l-thin[aria-orientation=vertical]"
    end

    test "takes the caller's layout" do
      render_inline(SeparatorComponent.new(class: "w-full"))

      assert_selector "hr.border-border.w-full"
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
