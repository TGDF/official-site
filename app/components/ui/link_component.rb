# frozen_string_literal: true

module Ui
  # A link in the primary colour. A variant says how it shows itself as a link; an image link
  # rounds its focus ring to the image's corners.
  class LinkComponent < ViewComponent::Base
    include LooksHelper

    def initialize(href:, variant: :underline, **html)
      super()
      @href = href
      @variant = variant
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: look(:link, variant: @variant, class: @html[:class]))
    end
  end
end
