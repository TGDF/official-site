# frozen_string_literal: true

module Ui
  # A link in the primary colour. A variant says how it shows itself as a link.
  class LinkComponent < ViewComponent::Base
    BASE = "text-primary #{States::FOCUS}".freeze
    VARIANTS = {
      underline: "hover:underline",
      emphasis: "hover:text-primary-hover",
      inline: "underline hover:text-primary-hover",
      # A link around an image, its focus ring rounded to the image's corners.
      image: "inline-block rounded-control"
    }.freeze

    def initialize(href:, variant: :underline, **html)
      super()
      @href = href
      @variant = variant
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: class_names(BASE, VARIANTS.fetch(@variant), @html[:class]))
    end
  end
end
