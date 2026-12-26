# frozen_string_literal: true

module Ui
  # Records in rows: header cells through `with_column`, body rows as content, all drawn by the
  # TableRow, TableCell and TableHeaderCell atoms; the rows' rules collapse as Tailwind's preflight
  # sets every table. Below md the header goes and each row is a block, its values under the record's
  # name. From md the table scrolls sideways inside its own frame when it is wider than its
  # container, so the surface a template places around it never clips it.
  class TableComponent < ViewComponent::Base
    renders_many :columns, "Ui::TableHeaderCellComponent"
  end
end
