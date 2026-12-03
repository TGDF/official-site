# frozen_string_literal: true

module Ui
  # Rich text set with the typography plugin.
  class ProseComponent < ViewComponent::Base
    # Long words and URLs break inside the frame instead of widening the page.
    BASE = "prose break-words"
    WIDTHS = { readable: nil, full: "max-w-none" }.freeze
    TONES = { default: "prose-theme", inverse: "prose-inverse" }.freeze

    def initialize(width: :full, tone: :default, tag: :div, **html)
      super()
      @width = width
      @tone = tone
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: class_names(BASE, WIDTHS.fetch(@width), TONES.fetch(@tone), @html[:class]))
    end
  end
end
