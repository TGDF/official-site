# frozen_string_literal: true

module Ui
  # A link in the primary colour. A variant says how it shows itself as a link; an image link
  # rounds its focus ring to the image's corners.
  class LinkComponent < ViewComponent::Base
    include LooksHelper

    def initialize(href:, variant: :underline, align: :inherit, flow: :normal, **html)
      super()
      @href = href
      @axes = { variant:, align:, flow: }
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: look(:link, **@axes, class: @html[:class]))
    end
  end
end
