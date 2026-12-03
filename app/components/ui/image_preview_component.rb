# frozen_string_literal: true

module Ui
  # A small preview of an uploaded image.
  class ImagePreviewComponent < ViewComponent::Base
    def initialize(src:, alt: nil)
      super()
      @src = src
      @alt = alt
    end

    def call
      image_tag(@src, alt: @alt, class: "h-16 w-auto rounded-md")
    end
  end
end
