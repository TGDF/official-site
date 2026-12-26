# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line.
  # Below md a row is a block with a line for each value, so a value names its column with `label:`; the
  # record's name and its actions need none, and a labelled cell without a value is left out there.
  # A `strong` value names the record, in the row's own colour; any other is muted beside it.
  class TableCellComponent < ViewComponent::Base
    include LooksHelper

    def initialize(weight: :normal, label: nil)
      super()
      @label = label
      @weight = weight
    end

    def call
      tag.td(safe_join([ caption, content ].compact), class: look(:table_cell, weight: @weight, class: ("max-md:hidden" if @label && content.blank?)))
    end

    private

    def caption = (tag.span(@label, class: look(:table_cell, :label)) if @label)
  end
end
