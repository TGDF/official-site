# frozen_string_literal: true

module Ui
  # @display theme admin
  # A data table listing records in an admin index card, with header cells for its columns and one
  # row per record. A table wider than its card scrolls sideways inside the card.
  #
  # - Level: Component
  # - Kind: Tables
  # - Used in: app/views/admin/agenda_days/index.html.erb, app/views/admin/agenda_tags/index.html.erb, app/views/admin/agenda_times/index.html.erb, app/views/admin/agendas/index.html.erb and 13 more
  class TableComponentPreview < ViewComponent::Preview
    # The administrators: a long email and a deactivated, dimmed record.
    def default
      render_with_template
    end

    # The news: a long Chinese title that wraps inside its column.
    def long_title
      render_with_template
    end

    # No records: only the header row.
    def empty
      render_with_template
    end
  end
end
