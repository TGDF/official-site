# frozen_string_literal: true

module Ui
  # A column's header; its label never wraps, so a narrow table scrolls instead.
  class TableHeaderCellComponent < ViewComponent::Base
    include LooksHelper

    def call
      tag.th(content, class: look(:table_header_cell))
    end
  end
end
