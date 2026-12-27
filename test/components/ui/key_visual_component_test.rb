# frozen_string_literal: true

require "test_helper"

module Ui
  class KeyVisualComponentTest < ViewComponent::TestCase
    test "draws the slide at the asked size as a decoration" do
      slide = Slider.create!(language: :"zh-TW", page: :home, image: fixture_file_upload("slide_1.jpg"))

      render_inline(KeyVisualComponent.new(slide:, variant: :legacy_large))

      assert_selector "div[aria-hidden=true] img[alt='']"
      assert_includes page.find("img")[:src], slide.image.variant(:legacy_large).variation.key
    end

    test "shows one flat colour without a slide where it runs behind other parts" do
      render_inline(KeyVisualComponent.new(edge: :full))

      assert_no_selector "img, .hatch"
      assert_equal DesignSystem.registry.look(:key_visual, :picture, edge: :full, filled: false).split.sort, page.find("div > span:last-child")[:class].split.sort
    end

    test "shows hatching without a slide" do
      render_inline(KeyVisualComponent.new)

      assert_no_selector "img"
      assert_equal DesignSystem.registry.look(:key_visual, :picture, filled: false).split.sort, page.find("div > span:last-child")[:class].split.sort
    end
  end
end
