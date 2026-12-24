# frozen_string_literal: true

module Ui
  # A full-width strip in the brand colour, or in the secondary or muted colour for a quieter mark. The brand
  # and secondary ones are an inverse tone scope (`data-tone="inverse"`), so every atom on them keeps its
  # default look in the strip's colours: text, rules, outlines and focus rings draw in the strip's
  # foreground, and a primary button turns to it. The size is its space above and below; its content keeps
  # its own space at the sides, as the page's container does. Marked `aria-current="time"`, a strip turns
  # to the brand colour, as the agenda's start time does while its slots run.
  class StripComponent < ViewComponent::Base
    include LooksHelper

    def initialize(size:, tag: :div, tone: :brand, **html)
      super()
      @tag = tag
      @tone = tone
      @size = size
      @html = html
    end

    def call
      content_tag(@tag, content, **@html.except(:class, :data), data:,
                                 class: look(:strip, tone: @tone, size: @size, class: @html[:class]))
    end

    private

    def data = { tone: ("inverse" unless @tone == :muted), **@html.fetch(:data, {}) }.compact
  end
end
