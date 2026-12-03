# frozen_string_literal: true

require "test_helper"

module Ui
  class SeparatorComponentTest < ViewComponent::TestCase
    test "draws a rule with the caller's spacing" do
      render_inline(SeparatorComponent.new(class: "my-4"))

      assert_selector "hr.my-4"
    end
  end
end
