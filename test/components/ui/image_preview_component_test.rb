# frozen_string_literal: true

require "test_helper"

module Ui
  class ImagePreviewComponentTest < ViewComponent::TestCase
    test "draws the source in the box of the slider's preview variant" do
      render_inline(ImagePreviewComponent.new(src: "/slide.png", alt: ""))

      assert_selector "img.block.max-w-full[src='/slide.png'][alt=''][width='144'][height='64']"
    end
  end
end
