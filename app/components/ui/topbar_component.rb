# frozen_string_literal: true

module Ui
  # The bar across the top of a page. A bar lines its content up at its end over a card surface
  # ruled off from the page; a plain bar takes the page's own surface and leaves its layout to the
  # caller. A sticky bar stays at the top as the page scrolls.
  class TopbarComponent < ViewComponent::Base
    VARIANTS = {
      bar: "flex h-16 items-center justify-end gap-4 border-b border-border bg-card px-6",
      plain: "bg-background"
    }.freeze
    # Alias for callers not yet moved.
    VARIANT_ALIASES = { admin: :bar }.freeze
    POSITIONS = { static: nil, sticky: "sticky top-0 z-sticky" }.freeze

    def initialize(variant: :bar, position: :static, **html)
      super()
      @variant = VARIANT_ALIASES.fetch(variant, variant)
      @position = position
      @html = html
    end

    def call
      tag.header(content, **@html, class: class_names(VARIANTS.fetch(@variant), POSITIONS.fetch(@position), @html[:class]))
    end
  end
end
