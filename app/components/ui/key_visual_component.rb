# frozen_string_literal: true

module Ui
  # The year's key visual behind a bright band, both slanted, as the front marks the head and the foot of
  # a page and its open menu. It is a decoration drawn from a slide, so it has no text of its own; a year
  # without a slide shows hatching. `edge:` is the edge it hangs from or stands on, and its parent gives
  # it a height; `full` runs from the top edge to the bottom one behind other parts, so without a slide it
  # is one flat colour.
  class KeyVisualComponent < ViewComponent::Base
    include LooksHelper

    def initialize(slide: nil, variant: :large, edge: :top, **html)
      super()
      @slide = slide
      @variant = variant
      @axes = { edge:, filled: slide.present? }
      @html = html
    end

    def call
      tag.div(**@html, class: look(:key_visual, **@axes, class: @html[:class]), aria: { hidden: true }) do
        tag.span(class: look(:key_visual, :band, **@axes)) + tag.span(picture, class: look(:key_visual, :picture, **@axes))
      end
    end

    private

    def picture = (image_tag(@slide.image_url(@variant), alt: "", class: look(:key_visual, :image, **@axes)) if @slide)
  end
end
