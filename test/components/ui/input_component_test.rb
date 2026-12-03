# frozen_string_literal: true

require "test_helper"

module Ui
  class InputComponentTest < ViewComponent::TestCase
    test "renders the attribute's control with the input look" do
      render_inline(InputComponent.new(object_name: :room, method: :name, object: Room.new(name: "R0")))

      assert_selector "input#room_name[name='room[name]'][value=R0].border-input.px-3"
      assert_no_selector "[object]"
    end

    test "gives every helper the same box, the text area included" do
      boxes = %i[text_field date_field text_area].map do |as|
        render_inline(InputComponent.new(object_name: :room, method: :name, as:))
        page.first("input, textarea")[:class].split
      end

      assert_equal 1, boxes.uniq.size
      assert_empty InputComponent::BASE.split - boxes.first
    end

    test "marks the control of an invalid attribute without wrapping it" do
      room = Room.new.tap(&:validate)
      render_inline(InputComponent.new(object_name: :room, method: :name, object: room))

      assert_selector "input#room_name[aria-invalid=true]"
      assert_no_selector ".field_with_errors"
    end

    test "refuses a helper that is not an input" do
      assert_raises(ArgumentError) { InputComponent.new(object_name: :room, method: :name, as: :fields_for) }
    end
  end
end
