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

      assert_selector "i.size-icon-lg.text-icon-lg\\!.text-center", visible: :all
    end

    test "sits in the medium box by default" do
      render_inline(IconComponent.new(name: "edit"))

      assert_equal "#{look(:icon)} fa-edit", page.find("i", visible: :all)[:class]
      assert_selector "i.size-icon-md.text-icon-md\\!", visible: :all
    end

    test "keeps the surrounding font size inline" do
      render_inline(IconComponent.new(name: "clock-o", size: :inline))

      assert_equal "fa fa-clock-o", page.find("i", visible: :all)[:class]
    end

    test "takes a tone, a turn and the caller's layout" do
      render_inline(IconComponent.new(name: "caret-down", tone: :muted, turn: :on_open, class: "ml-auto shrink-0"))

      assert_selector "i.fa-caret-down.text-muted-foreground.group-data-open\\/disclosure\\:rotate-180.ml-auto.shrink-0", visible: :all
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)
  end
end
