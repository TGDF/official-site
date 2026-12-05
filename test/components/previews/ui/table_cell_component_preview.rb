# frozen_string_literal: true

module Ui
  # @display theme admin
  # A table body cell holding one value of a record: emphasis for its id or name, muted for a
  # secondary value such as an author or a language.
  #
  # - Level: Atom
  # - Kind: Tables
  # - Used in: app/views/admin/days/_day.html.erb, app/views/admin/tags/_tag.html.erb, app/views/admin/sessions/_session.html.erb and 13 more
  class TableCellComponentPreview < ViewComponent::Preview
    # A room's name and a date in each variant; in a narrow table the date wraps unless wrap is none.
    # @display max_width 360px
    # @param variant select {{ Ui::TableCellComponent::VARIANTS.keys }}
    # @param wrap select {{ Ui::TableCellComponent::WRAPS.keys }}
    def default(variant: :default, wrap: :normal)
      render_with_template(locals: { variant: variant.to_sym, wrap: wrap.to_sym })
    end

    # The same row in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/table_cell_component_preview/default", locals: { variant: :default, wrap: :normal })
    end
  end
end
