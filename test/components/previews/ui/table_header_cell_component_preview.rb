# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  # A table header cell naming one column, given to the table through `with_column`; its label
  # never wraps.
  #
  # - Level: Atom
  # - Kind: Tables
  # - Used in: app/components/ui/table_component.rb
  class TableHeaderCellComponentPreview < ViewComponent::Preview
    # The header cells above a sponsor's row.
    def default
      render_with_template
    end
  end
end
