# frozen_string_literal: true

module Ui
  # @display theme admin
  # A table body cell holding one value of a record: emphasis for its id or name, muted for a
  # secondary value such as an author or a language.
  #
  # - Level: Part of Table
  # - Kind: Tables
  # - Used in: app/views/admin/agenda_days/_agenda_day.html.erb, app/views/admin/agenda_tags/_agenda_tag.html.erb, app/views/admin/agenda_times/_agenda_time.html.erb, app/views/admin/agendas/_agenda.html.erb and 13 more
  class TableCellComponentPreview < ViewComponent::Preview
    # A room's name and a date in each variant; in a narrow table the date wraps unless wrap is none.
    # @display max_width 360px
    # @param variant select {{ Ui::TableCellComponent::VARIANTS.keys }}
    # @param wrap select {{ Ui::TableCellComponent::WRAPS.keys }}
    def default(variant: :default, wrap: :normal)
      render_with_template(locals: { variant: variant.to_sym, wrap: wrap.to_sym })
    end
  end
end
