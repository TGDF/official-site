# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line.
  # The variant names how prominent the value is; wrap: :none keeps a short machine value, such as
  # a date, on one line.
  class TableCellComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :default, wrap: :normal)
      super()
      @variant = variant
      @wrap = wrap
    end

    def call
      tag.td(content, class: look(:table_cell, variant: @variant, wrap: @wrap))
    end
  end
end
