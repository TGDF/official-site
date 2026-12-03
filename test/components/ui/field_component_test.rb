# frozen_string_literal: true

require "test_helper"

module Ui
  class FieldComponentTest < ViewComponent::TestCase
    test "stacks the label, the control and the hint one gap apart" do
      render_inline(FieldComponent.new(label: "Name", hint: "Shown on the agenda")) { "Control" }

      assert_selector "div.flex.flex-col.gap-2", text: "Name"
      assert_selector "div.flex-col > p", text: "Shown on the agenda"
    end

    test "renders no hint when none is given" do
      render_inline(FieldComponent.new(label: "Name")) { "Control" }

      assert_no_selector "p"
    end
  end
end
