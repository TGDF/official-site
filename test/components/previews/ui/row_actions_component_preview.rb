# frozen_string_literal: true

module Ui
  # @display theme admin
  # The ghost buttons acting on one table row, placed in the row's last cell and lined up with the
  # column's header.
  #
  # - Level: Part of Table
  # - Kind: Frames
  # - Used in: app/views/admin/days/_day.html.erb, app/views/admin/tags/_tag.html.erb, app/views/admin/sessions/_session.html.erb and 13 more
  class RowActionsComponentPreview < ViewComponent::Preview
    # Edit and delete actions in a room's row.
    def default
      render_with_template
    end

    # A single action, as on the signed-in administrator's own row.
    def single
      render_with_template
    end

    # Edit and delete actions in the front theme, as a shared part shows in each theme.
    # @display theme front
    def front
      render_with_template(template: "ui/row_actions_component_preview/default")
    end
  end
end
