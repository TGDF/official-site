# frozen_string_literal: true

require "test_helper"

module Ui
  class IconComponentTest < ViewComponent::TestCase
    test "draws the icon hidden from assistive technology" do
      render_inline(IconComponent.new(name: "square-pen"))

      assert_selector "svg[data-icon=square-pen][aria-hidden=true] > path", visible: :all
    end

    test "takes a size, a tone and the caller's layout" do
      render_inline(IconComponent.new(name: "chevron-down", size: :lg, tone: :muted, class: "ml-auto"))

      assert_selector "svg.size-icon-lg.text-muted-foreground.ml-auto", visible: :all
    end

    test "refuses a name Lucide does not have" do
      assert_raises(ArgumentError) { render_inline(IconComponent.new(name: "newspaper-o")) }
    end
  end
end
