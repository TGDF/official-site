# frozen_string_literal: true

require "test_helper"

module Ui
  class ImagePreviewComponentTest < ViewComponent::TestCase
    test "shows the image at preview height" do
      render_inline(ImagePreviewComponent.new(src: "/logo.png", alt: ""))

      assert_selector "img.h-16.rounded-md[src='/logo.png'][alt='']"
    end
  end
end
