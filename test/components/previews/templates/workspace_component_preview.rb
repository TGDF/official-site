# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme admin
  # A page with one work area: the title as its h1, then a card with a toolbar above the area, or an
  # empty state when there is nothing to work on.
  #
  # - Level: Template
  # - Used in: app/views/admin/agendas/show.html.erb
  class WorkspaceComponentPreview < ViewComponent::Preview
    # The agenda of one day: the toolbar, the day tabs and the place of the editor.
    def default
      render_with_template
    end

    # No days yet: the empty state offering to add the first.
    def empty
      render_with_template
    end
  end
end
