# frozen_string_literal: true

require "test_helper"

module Ui
  class IconComponentTest < ViewComponent::TestCase
    test "hides the icon from assistive technology" do
      render_inline(IconComponent.new(name: "edit", size: :md))

      assert_selector "i.fa.fa-edit.h-5.w-5[aria-hidden=true]", visible: :all
    end
  end
end
