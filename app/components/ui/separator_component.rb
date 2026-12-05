# frozen_string_literal: true

module Ui
  # A rule between two parts of a block, across it or down it. A solid rule draws in the border
  # colour; a dashed one is a minor line of a grid; an inverse one sits on the primary band and
  # draws in its foreground colour.
  class SeparatorComponent < ViewComponent::Base
    VARIANTS = { solid: "border-border", dashed: "border-dashed border-border", inverse: "border-primary-foreground" }.freeze
    ORIENTATIONS = { horizontal: nil, vertical: "h-full border-t-0 border-l" }.freeze

    def initialize(variant: :solid, orientation: :horizontal, **html)
      super()
      @variant = variant
      @orientation = orientation
      @html = html
    end

    def call
      tag.hr(**@html, class: class_names(VARIANTS.fetch(@variant), ORIENTATIONS.fetch(@orientation), @html[:class]),
                      aria: { orientation: (@orientation if @orientation == :vertical) }.compact.presence)
    end
  end
end
