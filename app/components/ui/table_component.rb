# frozen_string_literal: true

module Ui
  # Records in rows: header cells through `with_column`, body rows as content, all drawn by the
  # TableRow, TableCell and TableHeaderCell atoms; the rows' rules collapse as Tailwind's preflight
  # sets every table. The table scrolls sideways inside its own frame when it is wider than its
  # container, so the surface a template places around it never clips it.
  class TableComponent < ViewComponent::Base
    renders_many :columns, "Ui::TableHeaderCellComponent"
  end
end
