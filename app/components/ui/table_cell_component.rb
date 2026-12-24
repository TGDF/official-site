# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line.
  # The variant names how prominent the value is.
  class TableCellComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :default)
      super()
      @variant = variant
    end

    def call
      tag.td(content, class: look(:table_cell, variant: @variant))
    end
  end
end
