# frozen_string_literal: true

require "test_helper"

module Ui
  class LabelComponentTest < ViewComponent::TestCase
    test "labels the control with no margin of its own" do
      render_inline(LabelComponent.new(object_name: :room, method: :name, text: "Name"))

      assert_selector "label[for=room_name].font-medium", text: "Name"
      assert_no_selector "label[class*='m-'], label[class*='mt-'], label[class*='ml-']"
    end
  end
end
