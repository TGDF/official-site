# frozen_string_literal: true

module Ui
  # @display theme admin
  # A table row for one record; a disabled row, such as a deactivated administrator, is dimmed.
  #
  # - Level: Part of Table
  # - Kind: Tables
  # - Used in: app/components/ui/table_component.html.erb, app/views/admin/agenda_days/_agenda_day.html.erb, app/views/admin/agenda_tags/_agenda_tag.html.erb, app/views/admin/agenda_times/_agenda_time.html.erb and 14 more
  class TableRowComponentPreview < ViewComponent::Preview
    # An administrator's row, dimmed once the account is deactivated.
    # @param disabled toggle
    def default(disabled: false)
      render_with_template(locals: { disabled: })
    end
  end
end
