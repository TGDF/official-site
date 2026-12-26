# frozen_string_literal: true

module Ui
  # A full-width strip in the brand colour, or in the muted colour for a quieter mark. The brand one is an
  # inverse tone scope (`data-tone="inverse"`), so every atom on it keeps its default look in the strip's
  # colours: text, links, rules and focus outlines draw in the strip's foreground, and a primary button
  # in the secondary colour. The size is its space above and below; its content keeps
  # its own space at the sides, as the page's container does. `cut:` takes its bottom right corner off, as
  # the bar naming a picture has, or a muted one's bottom left corner. Marked `aria-current="time"`, a strip turns
  # to the secondary colour, as the agenda's start time does while its slots run.
  class StripComponent < ViewComponent::Base
    include LooksHelper

    def initialize(size:, tag: :div, tone: :brand, cut: :none, **html)
      super()
      @tag = tag
      @tone = tone
      @axes = { size:, tone:, cut: }
      @html = html
    end

    def call
      content_tag(@tag, content, **@html.except(:class, :data), data:,
                                 class: look(:strip, **@axes, class: @html[:class]))
    end

    private

    def data = { tone: ("inverse" if @tone == :brand), **@html.fetch(:data, {}) }.compact
  end
end
