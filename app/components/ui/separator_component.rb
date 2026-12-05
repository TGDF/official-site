# frozen_string_literal: true

module Ui
  # A rule between two parts of a block, across it or down it. A plain rule takes the text colour;
  # a solid or dashed one draws in the border colour, as the lines of a grid do.
  class SeparatorComponent < ViewComponent::Base
    VARIANTS = { plain: nil, solid: "border-border", dashed: "border-dashed border-border" }.freeze
    ORIENTATIONS = { horizontal: nil, vertical: "h-full border-t-0 border-l" }.freeze

    def initialize(variant: :plain, orientation: :horizontal, **html)
      super()
      @variant = variant
      @orientation = orientation
      @html = html
    end

    def call
      tag.hr(**@html, class: class_names(VARIANTS.fetch(@variant), ORIENTATIONS.fetch(@orientation), @html[:class]).presence,
                      aria: { orientation: (@orientation if @orientation == :vertical) }.compact.presence)
    end
  end
end
