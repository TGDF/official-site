# frozen_string_literal: true

require "test_helper"

module Ui
  class IconComponentTest < ViewComponent::TestCase
    test "hides the icon from assistive technology" do
      render_inline(IconComponent.new(name: "edit", size: :md))

      assert_selector "i.fa.fa-edit[aria-hidden=true]", visible: :all
    end

    test "draws the glyph at its box's height, centred" do
      render_inline(IconComponent.new(name: "edit", size: :md))

      assert_selector "i.h-5.w-5.text-xl\\!.leading-5\\!.text-center", visible: :all
    end

    test "keeps the surrounding font size without a size" do
      render_inline(IconComponent.new(name: "clock-o", size: :none))

      assert_equal "fa fa-clock-o", page.find("i", visible: :all)[:class]
    end

    test "takes the subtle tone" do
      render_inline(IconComponent.new(name: "caret-down", tone: :subtle))

      assert_selector "i.fa-caret-down.text-subtle-foreground", visible: :all
    end
  end
end
