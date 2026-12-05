# frozen_string_literal: true

module Ui
  # A full-width strip in the primary colour. Controls on it ring in its foreground colour, and a
  # rule on it draws in that colour too (SeparatorComponent's :inverse). The padding names how
  # much the strip holds: a heading, a short section, or a whole block of the page.
  class BandComponent < ViewComponent::Base
    BASE = "bg-primary text-primary-foreground break-words focus-inverse"
    PADDINGS = { none: nil, sm: "px-4 py-2", md: "py-4", lg: "py-16" }.freeze

    def initialize(tag: :div, padding: :none, **html)
      super()
      @tag = tag
      @padding = padding
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: class_names(BASE, PADDINGS.fetch(@padding), @html[:class]))
    end
  end
end
