# frozen_string_literal: true

require "test_helper"

module Ui
  class CheckboxComponentTest < ViewComponent::TestCase
    test "renders the checkbox after its hidden unchecked value" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible))

      assert_selector "input[type=hidden][value='0'] + input[type=checkbox]#menu_item_visible.border-input", visible: :all
    end

    test "draws the checked box in the primary colour with the shared focus ring" do
      render_inline(CheckboxComponent.new(object_name: :menu_item, method: :visible))

      assert_empty "text-primary #{States::FOCUS}".split - page.find_field(type: "checkbox")[:class].split
    end
  end
end
