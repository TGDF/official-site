# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme admin
  # A page editing one view, as the agenda editor: the title as its h1, then a card with the toolbar
  # acting on the view above the editing organism, or an empty state when there is nothing to edit.
  #
  # - Level: Template
  # - Used in: app/views/admin/agendas/show.html.erb
  class EditorComponentPreview < ViewComponent::Preview
    # The agenda of one day: the toolbar, the day tabs and the editor's place.
    def default
      render_with_template
    end

    # No days yet: the empty state offering to add the first.
    def empty
      render_with_template
    end
  end
end
