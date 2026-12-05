# frozen_string_literal: true

require "test_helper"

module Ui
  class CheckboxComponentTest < ViewComponent::TestCase
    test "renders the ui-sdk checkbox after its hidden unchecked value" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible))

      assert_selector "input[type=hidden][name='menu_item[visible]'][value='0'] + ui-checkbox#menu_item_visible[name='menu_item[visible]'][value='1']",
                      visible: :all
    end

    test "starts checked from the record's value, and shows it before the script runs" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible, object: MenuItem.new(visible: true)))

      assert_selector "ui-checkbox[default-checked][data-checked] ui-checkbox-indicator[data-checked]"
    end

    test "starts unchecked without a value" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible, object: MenuItem.new(visible: false)))

      assert_no_selector "ui-checkbox[default-checked]"
      assert_no_selector "[data-checked]"
    end

    test "leaves its name and default to the group around it" do
      render_inline(CheckboxComponent.new(object_name: :session, method: :room_ids, checked_value: 2, unchecked_value: nil,
                                          group: true, checked: true))

      assert_selector "ui-checkbox[value='2'][data-checked]:not([name]):not([default-checked])"
      assert_no_selector "input[type=hidden]", visible: :all
    end

    test "keeps the native checkbox when asked" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible, native: true))

      assert_selector "input[type=checkbox]#menu_item_visible"
      assert_no_selector "ui-checkbox"
    end

    test "draws the checked box in the primary colour with the shared focus ring" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible))

      assert_empty "data-checked:bg-primary #{States::FOCUS} #{States::INVALID}".split - page.find("ui-checkbox")[:class].split
    end
  end
end
