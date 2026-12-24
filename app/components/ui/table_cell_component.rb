# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line.
  # Its `weight:` and `tone:` are a Text's.
  class TableCellComponent < ViewComponent::Base
    include LooksHelper

    def initialize(weight: :normal, tone: :inherit)
      super()
      @weight = weight
      @tone = tone
    end

    def call
      tag.td(content, class: look(:table_cell, weight: @weight, tone: @tone))
    end
  end
end
