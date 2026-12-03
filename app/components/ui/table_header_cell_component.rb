# frozen_string_literal: true

module Ui
  # A column's header; its label never wraps, so a narrow table scrolls instead.
  class TableHeaderCellComponent < ViewComponent::Base
    BASE = "whitespace-nowrap px-4 py-3 text-left text-sm font-medium text-muted-foreground"

    def call
      tag.th(content, class: BASE)
    end
  end
end
