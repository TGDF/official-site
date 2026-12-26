# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line.
  # A `strong` value names the record, in the row's own colour; any other is muted beside it.
  class TableCellComponent < ViewComponent::Base
    include LooksHelper

    def initialize(weight: :normal)
      super()
      @weight = weight
    end

    def call
      tag.td(content, class: look(:table_cell, weight: @weight))
    end
  end
end
