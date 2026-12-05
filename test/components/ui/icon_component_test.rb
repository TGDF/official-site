# frozen_string_literal: true

require "test_helper"

module Ui
  class IconComponentTest < ViewComponent::TestCase
    test "hides the icon from assistive technology" do
      render_inline(IconComponent.new(name: "edit"))

      assert_selector "i.fa.fa-edit[aria-hidden=true]", visible: :all
    end

    test "draws the glyph at its box's height, centred" do
      render_inline(IconComponent.new(name: "edit", size: :lg))

      assert_selector "i.size-5.glyph-5\\!.text-center", visible: :all
    end

    test "sits in the medium box by default" do
      render_inline(IconComponent.new(name: "edit"))

      assert_selector "i.size-4.glyph-4\\!", visible: :all
    end

    test "keeps the surrounding font size without a size" do
      render_inline(IconComponent.new(name: "clock-o", size: :none))

      assert_equal "fa fa-clock-o", page.find("i", visible: :all)[:class]
    end

    test "takes the muted tone, also by its old name" do
      %i[muted subtle].each do |tone|
        render_inline(IconComponent.new(name: "caret-down", tone:))

        assert_selector "i.fa-caret-down.text-muted-foreground", visible: :all
      end
    end
  end
end
