# frozen_string_literal: true

module Ui
  # A data table: header cells through `with_column`, body rows as content. The table scrolls
  # sideways inside its own frame when it is wider than its container, so a card never clips it.
  class TableComponent < ViewComponent::Base
    renders_many :columns, "Ui::TableHeaderCellComponent"
  end
end
