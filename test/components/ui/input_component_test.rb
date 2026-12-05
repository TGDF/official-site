# frozen_string_literal: true

require "test_helper"

module Ui
  class InputComponentTest < ViewComponent::TestCase
    test "renders the attribute's control with the input look" do
      render_inline(InputComponent.new(object_name: :room, method: :name, object: Room.new(name: "R0")))

      assert_selector "input#room_name[name='room[name]'][value=R0]"
      assert_equal look(:input, kind: :line), page.find("input")[:class]
      assert_no_selector "[object]"
    end

    test "gives every helper the same box, one line tall except the text area" do
      boxes = %i[text_field date_field time_field number_field password_field text_area].to_h do |as|
        render_inline(InputComponent.new(object_name: :room, method: :name, as:))
        [ as, page.first("input, textarea")[:class].split ]
      end

      assert_equal 1, boxes.except(:text_area).values.uniq.size
      assert_equal look(:input, kind: :line).split, boxes[:date_field]
      assert_equal look(:input, kind: :area).split, boxes[:text_area]
      assert_includes boxes[:date_field], "h-control-md"
      assert_not_includes boxes[:text_area], "h-control-md"
    end

    test "passes a type to the native element" do
      render_inline(InputComponent.new(object_name: :session, method: :duration, type: "number"))

      assert_selector "input#session_duration[type=number]"
    end

    test "leaves the control of an invalid attribute unwrapped; its Field marks it invalid" do
      room = Room.new.tap(&:validate)
      render_inline(InputComponent.new(object_name: :room, method: :name, object: room))

      assert_selector "input#room_name:not([aria-invalid])"
      assert_no_selector ".field_with_errors"
    end

    test "refuses a helper that is not an input" do
      assert_raises(ArgumentError) { InputComponent.new(object_name: :room, method: :name, as: :fields_for) }
    end

    test "takes layout from its caller" do
      render_inline(InputComponent.new(object_name: :room, method: :name, class: "min-w-0"))

      assert_selector "input.min-w-0.w-full"
    end

    private

    def look(...) = DesignSystem.registry.look(...)
  end
end
