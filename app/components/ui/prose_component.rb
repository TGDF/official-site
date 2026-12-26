# frozen_string_literal: true

module Ui
  # Rich text set with the typography plugin; long words and URLs break inside the frame instead of
  # widening the page. Its colours follow the theme, and on the strip its inverse scope. Its links answer the
  # pointer as a `Link` inside a sentence does.
  class ProseComponent < ViewComponent::Base
    include LooksHelper

    def initialize(width: :full, tag: :div, **html)
      super()
      @width = width
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: look(:prose, width: @width, class: @html[:class]))
    end
  end
end
