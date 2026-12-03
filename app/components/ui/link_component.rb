# frozen_string_literal: true

module Ui
  # A text link.
  class LinkComponent < ViewComponent::Base
    VARIANTS = {
      underline: "text-primary hover:underline",
      emphasis: "text-primary hover:text-link-hover",
      inline: "text-primary underline hover:text-link-hover"
    }.freeze

    def initialize(href:, variant: :underline, **html)
      super()
      @href = href
      @variant = variant
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: class_names(VARIANTS.fetch(@variant), @html[:class]))
    end
  end
end
