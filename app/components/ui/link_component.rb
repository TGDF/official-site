# frozen_string_literal: true

module Ui
  # A link in the primary colour. `underline:` says when it is underlined: on hover, always
  # as inside a sentence, or never as on a name or an image.
  class LinkComponent < ViewComponent::Base
    include LooksHelper

    def initialize(href:, underline: :hover, **html)
      super()
      @href = href
      @underline = underline
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: look(:link, underline: @underline, class: @html[:class]))
    end
  end
end
