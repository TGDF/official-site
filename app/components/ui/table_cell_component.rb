# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line.
  class TableCellComponent < ViewComponent::Base
    BASE = "min-w-24 px-4 py-3 text-sm"
    # How prominent the value is.
    VARIANTS = {
      default: nil,
      emphasis: "font-medium",
      muted: "text-muted-foreground"
    }.freeze

    def initialize(variant: :default)
      super()
      @variant = variant
    end

    def call
      tag.td(content, class: class_names(BASE, VARIANTS.fetch(@variant)))
    end
  end
end
