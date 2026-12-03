# frozen_string_literal: true

module Ui
  class TableCellComponent < ViewComponent::Base
    VARIANTS = {
      default: "px-4 py-3 text-sm",
      emphasis: "px-4 py-3 text-sm font-medium",
      muted: "px-4 py-3 text-sm text-muted-foreground"
    }.freeze

    def initialize(variant: :default)
      super()
      @variant = variant
    end

    def call
      tag.td(content, class: VARIANTS.fetch(@variant))
    end
  end
end
