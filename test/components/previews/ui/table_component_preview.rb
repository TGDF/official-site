# frozen_string_literal: true

module Ui
  # @display theme admin
  # A data table listing records, with header cells for its columns and one row per record.
  #
  # - Level: Component
  # - Kind: Tables
  # - Used in: app/views/admin/agenda_days/index.html.erb, app/views/admin/agenda_tags/index.html.erb, app/views/admin/agenda_times/index.html.erb, app/views/admin/agendas/index.html.erb and 13 more
  class TableComponentPreview < ViewComponent::Preview
    # Records listed, one of them deactivated.
    def default
      render_with_template
    end

    # No records: only the header row.
    def empty
      render_with_template
    end
  end
end
