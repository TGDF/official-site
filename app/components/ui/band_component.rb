# frozen_string_literal: true

module Ui
  # A full-width strip in the brand colour, or in the secondary colour for a quieter mark. It is an
  # inverse tone scope (`data-tone="inverse"`), so every atom on it keeps its default look in the
  # band's colours: text, rules, outlines and focus rings draw in the band's foreground, and a primary
  # button turns to it. The padding names how much the strip holds: a heading, a part, or a whole
  # section of the page. Marked `aria-current="time"`, a strip turns to the brand colour, as the
  # agenda's start time does while its slots run.
  class BandComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tag: :div, variant: :brand, padding: :none, **html)
      super()
      @tag = tag
      @variant = variant
      @padding = padding
      @html = html
    end

    def call
      content_tag(@tag, content, **@html.except(:class, :data), data: { **@html.fetch(:data, {}), tone: "inverse" },
                                 class: look(:band, variant: @variant, padding: @padding, class: @html[:class]))
    end
  end
end
