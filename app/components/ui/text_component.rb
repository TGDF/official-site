# frozen_string_literal: true

module Ui
  # A run of text at a size and a tone other than the page's own, such as a muted caption, a
  # form field's label (`size: :sm, weight: :strong, tone: :inherit`) or its hint (`size: :sm`). Without a
  # size it takes its container's, as inside a heading. The caller aligns or truncates it through `class:`.
  class TextComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tone: :muted, size: :inherit, weight: :normal, tag: :span, **html)
      super()
      @axes = { tone:, size:, weight: }
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: look(:text, **@axes, class: @html[:class]))
    end
  end
end
