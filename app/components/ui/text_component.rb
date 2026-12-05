# frozen_string_literal: true

module Ui
  # A run of text in a tone other than the page's own, such as a muted caption.
  class TextComponent < ViewComponent::Base
    TONES = {
      default: nil,
      muted: "text-muted-foreground",
      subtle: "text-subtle-foreground",
      primary: "text-primary"
    }.freeze
    SIZES = { base: nil, xs: "text-xs", sm: "text-sm", lg: "text-lg", xl: "text-xl" }.freeze
    WEIGHTS = { normal: nil, medium: "font-medium", semibold: "font-semibold" }.freeze

    def initialize(tone: :muted, size: :base, weight: :normal, tag: :span, **html)
      super()
      @tone = tone
      @size = size
      @weight = weight
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: class_names(SIZES.fetch(@size), WEIGHTS.fetch(@weight), TONES.fetch(@tone), @html[:class]))
    end
  end
end
