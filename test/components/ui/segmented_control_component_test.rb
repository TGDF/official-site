# frozen_string_literal: true

require "test_helper"

module Ui
  class SegmentedControlComponentTest < ViewComponent::TestCase
    setup do
      render_inline(SegmentedControlComponent.new(label: "時間刻度", name: "scale")) do |control|
        control.with_item(value: 5) { "5 分" }
        control.with_item(value: 15, checked: true) { "15 分" }
      end
    end

    test "groups its options under its label" do
      assert_selector "[role=radiogroup][aria-label='時間刻度'] input[type=radio][name=scale]", count: 2, visible: :all
    end

    test "names each option by its text and checks the one given" do
      assert_selector "label", text: "5 分" do
        assert_selector "input[value='5']:not([checked])", visible: :all
      end
      assert_selector "label", text: "15 分" do
        assert_selector "input[value='15'][checked]", visible: :all
      end
    end
  end
end
