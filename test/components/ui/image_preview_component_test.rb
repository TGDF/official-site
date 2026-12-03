# frozen_string_literal: true

require "test_helper"

module Ui
  class ImagePreviewComponentTest < ViewComponent::TestCase
    test "shows the image as a block at preview height" do
      render_inline(ImagePreviewComponent.new(src: "/logo.png", alt: ""))

      assert_selector "img.block.h-16.rounded-md[src='/logo.png'][alt='']"
    end
  end
end
