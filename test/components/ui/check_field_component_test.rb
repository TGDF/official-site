# frozen_string_literal: true

require "test_helper"

module Ui
  class CheckFieldComponentTest < ViewComponent::TestCase
    test "renders a field in its check layout around the given checkbox and label" do
      render_inline(CheckFieldComponent.new) { "Box and label" }

      assert_selector "ui-field > div.flex.items-center.gap-2", text: "Box and label"
    end
  end
end
