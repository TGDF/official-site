# frozen_string_literal: true

module Ui
  # An attached image drawn at the size of the variant it serves. Its box comes from the
  # variant, so no container stretches it; a narrower container scales it down.
  # `width: :full` is for full-bleed images such as banners, which span their container.
  class ImageComponent < ViewComponent::Base
    BASE = "block h-auto"
    WIDTHS = { variant: "max-w-full", full: "w-full" }.freeze
    ALIGNS = { start: nil, center: "mx-auto" }.freeze

    def initialize(record:, field:, variant:, alt: "", width: :variant, align: :start, **html)
      super()
      @record = record
      @field = field
      @variant = variant
      @alt = alt
      @width = width
      @align = align
      @html = html
    end

    def call
      image_tag(@record.public_send(:"#{@field}_url", @variant), alt: @alt, **dimensions, **@html,
                                                                  class: class_names(BASE, WIDTHS.fetch(@width), ALIGNS.fetch(@align), @html[:class]))
    end

    private

    # A filled variant has exactly its box; a fitted one only fits inside it, so it gets none.
    def dimensions
      transformations = @record.class.reflect_on_attachment(@field).named_variants.fetch(@variant).transformations
      width, height = transformations[:resize_to_fill]
      width ? { width:, height: } : {}
    end
  end
end
