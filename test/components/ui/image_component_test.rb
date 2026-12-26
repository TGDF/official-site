# frozen_string_literal: true

require "test_helper"

module Ui
  class ImageComponentTest < ViewComponent::TestCase
    test "draws the image at its variant's size, scaled down by a narrower container" do
      render_inline(ImageComponent.new(record: speakers(:speaker), field: :avatar, variant: :v1, alt: "Speaker"))

      assert_selector "img[width='384'][height='384'][alt='Speaker'].max-w-full.h-auto:not(.w-full)"
    end

    test "draws a slider's table preview at its own variant" do
      render_inline(ImageComponent.new(record: sliders(:home_slide), field: :image, variant: :preview))

      assert_selector "img[width='128'][height='64']"
    end

    test "spans its container when full width" do
      render_inline(ImageComponent.new(record: speakers(:speaker), field: :avatar, variant: :v1, width: :full))

      assert_selector "img.w-full:not(.max-w-full)"
    end

    test "cuts a corner inside a frame that marks it and takes the caller's place" do
      render_inline(ImageComponent.new(record: speakers(:speaker), field: :avatar, variant: :v1, cut: :md, class: "self-start", alt: "Speaker"))

      assert_selector "span.corner-tl-md.self-start > img.cut-tl-md:not(.self-start)[alt='Speaker']"
    end

    test "hatches the box its picture will take until there is one" do
      render_inline(ImageComponent.new(record: Speaker.new, field: :avatar, variant: :v1, width: :full, cut: :md, alt: "Speaker"))

      assert_no_selector "img"
      assert_selector "span.corner-tl-md > svg[data-empty][aria-hidden='true'][width='384'][height='384'].w-full.h-auto.cut-tl-md"
      assert_includes rendered_content, 'viewBox="0 0 384 384"'
    end

    test "gives a fitted variant no fixed box" do
      render_inline(ImageComponent.new(record: sites(:main), field: :logo, variant: :default))

      assert_selector "img:not([width]):not([height])"
    end
  end
end
