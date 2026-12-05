# frozen_string_literal: true

require "test_helper"

module Ui
  class FieldComponentTest < ViewComponent::TestCase
    test "stacks the label, the control and the hint one gap apart in a ui-sdk field" do
      render_inline(FieldComponent.new(label: label, hint: "Shown on the agenda")) { "Control" }

      assert_selector "ui-field.flex.flex-col.gap-related > ui-field-label[as-child] > label", text: "Name"
      assert_selector "ui-field > ui-field-description[as-child] > p", text: "Shown on the agenda"
    end

    test "renders no hint and no error when none is given" do
      render_inline(FieldComponent.new(label: label)) { "Control" }

      assert_no_selector "ui-field[invalid]"
      assert_no_selector "p"
    end

    test "marks the field invalid and shows each error under the control" do
      render_inline(FieldComponent.new(label: label, errors: [ "can't be blank", "is too short" ])) { "Control" }

      assert_selector "ui-field[invalid] > ui-field-error[match=true][as-child] > p.text-destructive", count: 2
      assert_text "is too short"
    end

    test "puts the control before its label on one row in the check layout" do
      render_inline(FieldComponent.new(label: label, layout: :check)) { ActionController::Base.helpers.tag.span("Box") }

      assert_selector "ui-field > div.flex.items-center.gap-related > span + ui-field-label > label"
    end

    private

    def label = ActionController::Base.helpers.tag.label("Name", for: "room_name")
  end
end
