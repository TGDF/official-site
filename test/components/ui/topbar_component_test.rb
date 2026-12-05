# frozen_string_literal: true

require "test_helper"

module Ui
  class TopbarComponentTest < ViewComponent::TestCase
    test "lines its content up at the end of the bar" do
      render_inline(TopbarComponent.new) { "Menu" }

      assert_selector "header.justify-end.border-b.bg-card:not(.sticky)", text: "Menu"
    end

    test "takes the page's surface and leaves its layout to the caller as a plain bar" do
      render_inline(TopbarComponent.new(variant: :plain, position: :sticky)) { "Menu" }

      assert_selector "header.bg-background.sticky.top-0.z-sticky:not(.border-b)", text: "Menu"
    end

    test "draws the old admin variant as the bar" do
      assert_equal header_classes(variant: :bar), header_classes(variant: :admin)
    end

    private

    def header_classes(**)
      render_inline(TopbarComponent.new(**)) { "Menu" }.at_css("header")[:class]
    end
  end
end
