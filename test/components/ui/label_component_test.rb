# frozen_string_literal: true

require "test_helper"

module Ui
  class LabelComponentTest < ViewComponent::TestCase
    test "labels the control above it" do
      render_inline(LabelComponent.new(object_name: :room, method: :name, text: "Name"))

      assert_selector "label[for=room_name].font-medium:not(.ml-2)", text: "Name"
    end

    test "labels a checkbox inline" do
      render_inline(LabelComponent.new(object_name: :room, method: :name, placement: :inline))

      assert_selector "label.ml-2"
    end
  end
end
