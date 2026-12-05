# frozen_string_literal: true

module Ui
  # A table body cell holding one value of a record. Its value wraps, but never narrower than a
  # few characters, so a narrow table scrolls instead of breaking Chinese text one glyph per line;
  # wrap: :none keeps a short machine value, such as a date, on one line.
  class TableCellComponent < ViewComponent::Base
    BASE = "min-w-24 px-4 py-3 text-body"
    # How prominent the value is.
    VARIANTS = {
      default: nil,
      emphasis: "font-medium",
      muted: "text-muted-foreground"
    }.freeze

    # Whether the value may wrap; a short machine value, such as a date, stays on one line.
    WRAPS = {
      normal: nil,
      none: "whitespace-nowrap"
    }.freeze

    def initialize(variant: :default, wrap: :normal)
      super()
      @variant = variant
      @wrap = wrap
    end

    def call
      tag.td(content, class: class_names(BASE, VARIANTS.fetch(@variant), WRAPS.fetch(@wrap)))
    end
  end
end
