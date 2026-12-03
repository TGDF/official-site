# frozen_string_literal: true

require "test_helper"

module Ui
  class TopbarComponentTest < ViewComponent::TestCase
    test "frames the content in the top bar" do
      render_inline(TopbarComponent.new) { "Menu" }

      assert_selector "header.border-b.bg-card > div.justify-between", text: "Menu"
    end
  end
end
