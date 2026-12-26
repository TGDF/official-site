# frozen_string_literal: true

module Ui
  # A link in the year's dark colour, or the text's own in the admin, turning to the text's under the
  # pointer. `underline:` says when it is underlined: on hover, always as inside a sentence, quietly as
  # on a record's name in a list, or never as on an image. `tone: :inherit` keeps the colour of the title it
  # is, and takes the link's under the pointer.
  class LinkComponent < ViewComponent::Base
    include LooksHelper

    def initialize(href:, underline: :hover, tone: :primary, **html)
      super()
      @href = href
      @axes = { underline:, tone: }
      @html = html
    end

    def call
      link_to(content, @href, **@html, class: look(:link, **@axes, class: @html[:class]))
    end
  end
end
