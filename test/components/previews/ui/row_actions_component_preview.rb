# frozen_string_literal: true

module Ui
  # @display theme admin
  # The buttons acting on one table row, placed in the row's last cell.
  #
  # - Level: Part of Table
  # - Kind: Frames
  # - Used in: app/views/admin/agenda_days/_agenda_day.html.erb, app/views/admin/agenda_tags/_agenda_tag.html.erb, app/views/admin/agenda_times/_agenda_time.html.erb, app/views/admin/agendas/_agenda.html.erb and 13 more
  class RowActionsComponentPreview < ViewComponent::Preview
    # Edit and delete actions in a record's row.
    def default
      render_with_template
    end
  end
end
