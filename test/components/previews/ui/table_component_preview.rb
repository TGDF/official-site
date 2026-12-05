# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # @display theme admin
  # A data table listing records in an admin index card, with header cells for its columns and one
  # row per record. A table wider than its card scrolls sideways inside the card.
  #
  # - Level: Organism
  # - Kind: Tables
  # - Used in: app/views/admin/blocks/index.html.erb, app/views/admin/tags/index.html.erb, app/views/admin/sessions/index.html.erb and 12 more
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
