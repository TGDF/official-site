# frozen_string_literal: true

module Ui
  # A link in the year's dark colour, or the text's own in the admin, turning to the text's under the
  # pointer. `underline:` says when it is underlined: on hover, always as inside a sentence, thicker under the
  # pointer, quietly as on a record's name in a list, by a line that draws itself as under a logo (`sweep`),
  # or never as on a picture. `tone: :inherit` keeps the colour of the title it is, and takes the link's under
  # the pointer; `monochrome` keeps it there too, for a title whose ground answers, or a logo.
  # A `stretched` one is a record's title and covers the nearest `relative` ancestor, so the whole record
  # opens it and the parts holding it answer the pointer (`record-hover`).
  class LinkComponent < ViewComponent::Base
    include LooksHelper

    def initialize(href:, underline: :hover, tone: :primary, stretched: false, **html)
      super()
      @href = href
      @axes = { underline:, tone:, stretched: }
      @html = html
    end

    def call
      link_to(content, @href, **@html, data: { stretched: ("" if @axes[:stretched]), **@html.fetch(:data, {}) }.compact, class: look(:link, **@axes, class: @html[:class]))
    end
  end
end
