# frozen_string_literal: true

module Ui
  # A small preview of an uploaded image: 64px high, as wide as the image's proportions make it.
  class ImagePreviewComponent < ViewComponent::Base
    def initialize(src:, alt: nil)
      super()
      @src = src
      @alt = alt
    end

    def call
      image_tag(@src, alt: @alt, class: "block h-16 w-auto rounded-md")
    end
  end
end
