# frozen_string_literal: true

module Ui
  # An attached image drawn at the size of the variant it serves. Its box comes from the
  # variant, so no container stretches it; a narrower container scales it down. Every size an
  # image is shown at, a table's preview included, is a variant in ImageVariants.
  # `width: :full` is for full-bleed images such as banners, which span their container. `cut:` takes the
  # top left corner off, by the theme's own size, inside a frame that marks it in the secondary colour.
  # `tone: :inverse` draws a logo as one white shape, for a dark ground. A record still without its image
  # keeps the variant's box, `data-empty` and hatched.
  class ImageComponent < ViewComponent::Base
    include LooksHelper

    def initialize(record:, field:, variant:, alt: "", width: :auto, cut: :none, tone: :default, **html)
      super()
      @record = record
      @field = field
      @variant = variant
      @alt = alt
      @axes = { width:, cut:, tone: }
      @html = html
    end

    def call
      return image(class: @html[:class]) if @axes[:cut] == :none

      tag.span(image, class: look(:image, :frame, **@axes, class: @html[:class]))
    end

    private

    def image(**placed)
      classes = look(:image, **@axes, **placed)
      return empty(classes) if url.blank?

      image_tag(url, alt: @alt, **dimensions, **@html, class: classes)
    end

    # An SVG scales by its own ratio as an image does, so the box is the one the picture will take.
    def empty(classes)
      tag.svg(viewBox: "0 0 #{dimensions.values.join(' ')}", **dimensions, **@html, data: { empty: "" }, aria: { hidden: true }, class: classes)
    end

    def url = @record.public_send(:"#{@field}_url", @variant)

    # A filled variant has exactly its box; a fitted one only fits inside it, so it gets none.
    def dimensions
      transformations = @record.class.reflect_on_attachment(@field).named_variants.fetch(@variant).transformations
      width, height = transformations[:resize_to_fill]
      width ? { width:, height: } : {}
    end
  end
end
