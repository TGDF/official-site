# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # A data table listing records in an admin index surface, with header cells for its columns and one
  # row per record. Its TableRow, TableCell and TableHeaderCell only show here. A table wider than its surface scrolls sideways inside it.
  #
  # - Level: Organism
  # - Kind: Tables
  # - Used in: app/views/admin/blocks/index.html.erb, app/views/admin/tags/index.html.erb, app/views/admin/sessions/index.html.erb and 12 more
  class TableComponentPreview < ViewComponent::Preview
    # The administrators: a long email and a deactivated, dimmed record.
    def default
      render_with_template
    end

    # A record's values, the place at the weight and tone chosen, beside its strong number and muted date;
    # the row dims once the record is disabled.
    # @param weight select {{ DesignSystem.registry.values(:table_cell, :weight) }}
    # @param tone select {{ DesignSystem.registry.values(:table_cell, :tone) }}
    # @param disabled toggle
    def cells(weight: :normal, tone: :inherit, disabled: false)
      render_with_template(locals: { weight: weight.to_sym, tone: tone.to_sym, disabled: })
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
