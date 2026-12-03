# frozen_string_literal: true

module Ui
  # The ghost buttons acting on one table row. The frame owns the gap between them and pulls them
  # out by their own padding (px-3), so the first icon lines up with the column's header text; the
  # labels never wrap, and a narrow table scrolls instead.
  class RowActionsComponent < ViewComponent::Base
    STYLE = "-mx-3 flex items-center gap-1 whitespace-nowrap"

    def call
      tag.div(content, class: STYLE)
    end
  end
end
