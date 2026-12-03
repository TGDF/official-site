# frozen_string_literal: true

require "test_helper"

module Ui
  class ImageComponentTest < ViewComponent::TestCase
    test "draws the image at its variant's size, scaled down by a narrower container" do
      render_inline(ImageComponent.new(record: speakers(:speaker), field: :avatar, variant: :v1, alt: "Speaker"))

      assert_selector "img[width='270'][height='270'][alt='Speaker'].max-w-full.h-auto:not(.w-full)"
    end

    test "spans its container when full width" do
      render_inline(ImageComponent.new(record: speakers(:speaker), field: :avatar, variant: :v1, width: :full, align: :center))

      assert_selector "img.w-full.mx-auto"
    end

    test "gives a fitted variant no fixed box" do
      render_inline(ImageComponent.new(record: sites(:main), field: :logo, variant: :default))

      assert_selector "img:not([width]):not([height])"
    end
  end
end
