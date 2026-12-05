# frozen_string_literal: true

module Ui
  # A full-width strip in the brand colour. It is an inverse tone scope (`data-tone="inverse"`), so
  # every atom on it keeps its default look in the band's colours: text, rules, outlines and focus
  # rings draw in the band's foreground, and a primary button turns to it. The padding names how
  # much the strip holds: a heading, a part, or a whole section of the page.
  class BandComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tag: :div, padding: :none, **html)
      super()
      @tag = tag
      @padding = padding
      @html = html
    end

    def call
      content_tag(@tag, content, **@html.except(:class, :data), data: { **@html.fetch(:data, {}), tone: "inverse" },
                                 class: look(:band, padding: @padding, class: @html[:class]))
    end
  end
end
