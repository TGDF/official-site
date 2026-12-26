# frozen_string_literal: true

module Ui
  # A link in the year's dark colour, or the text's own in the admin, turning to the text's under the
  # pointer. `underline:` says when it is underlined: on hover, always as inside a sentence, quietly as
  # on a record's name in a list, or never as on an image.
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
