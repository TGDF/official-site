# frozen_string_literal: true

module Ui
  # A data table: header cells through `with_column`, body rows as content.
  class TableComponent < ViewComponent::Base
    renders_many :columns, "Ui::TableHeaderCellComponent"
  end
end
