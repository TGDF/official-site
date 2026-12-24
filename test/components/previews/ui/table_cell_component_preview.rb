# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  # A table body cell holding one value of a record: emphasis for its id or name, muted for a
  # secondary value such as an author or a language.
  #
  # - Level: Atom
  # - Kind: Tables
  # - Used in: app/views/admin/tags/_tag.html.erb, app/views/admin/sessions/_session.html.erb and 12 more
  class TableCellComponentPreview < ViewComponent::Preview
    # A room's name and a date in each variant.
    # @display max_width 360px
    # @param variant select {{ DesignSystem.registry.values(:table_cell, :variant) }}
    def default(variant: :default)
      render_with_template(locals: { variant: variant.to_sym })
    end

    # The same row in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/table_cell_component_preview/default", locals: { variant: :default })
    end
  end
end
