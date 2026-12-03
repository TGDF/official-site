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
    # A room's name in each variant.
    # @param variant select {{ Ui::TableCellComponent::VARIANTS.keys }}
    def default(variant: :default)
      render_with_template(locals: { variant: variant.to_sym })
    end
  end
end
