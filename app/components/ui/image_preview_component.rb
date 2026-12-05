# frozen_string_literal: true

module Ui
  # A slider's row in the admin's table is the Image atom at the slider's preview variant,
  # `Ui::ImageComponent.new(record: slider, field: :image, variant: :preview)`; this draws the
  # given source in that box.
  # Alias for callers not yet moved.
  class ImagePreviewComponent < ViewComponent::Base
    def initialize(src:, alt: nil)
      super()
      @src = src
      @alt = alt
    end

    def call
      width, height = ImageVariants::SLIDER.fetch(:preview)[:resize_to_fill]
      image_tag(@src, alt: @alt, width:, height:, class: class_names(ImageComponent::BASE, ImageComponent::WIDTHS[:variant]))
    end
  end
end
