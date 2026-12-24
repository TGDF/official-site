# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # The ghost buttons acting on one table row, placed in the row's last cell and lined up with the
  # column's header.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: app/views/admin/tags/_tag.html.erb, app/views/admin/sessions/_session.html.erb and 12 more
  class RowActionsComponentPreview < ViewComponent::Preview
    # Edit and delete actions in a room's row.
    def default
      render_with_template
    end

    # A single action, as on the signed-in administrator's own row.
    def single
      render_with_template
    end
  end
end
