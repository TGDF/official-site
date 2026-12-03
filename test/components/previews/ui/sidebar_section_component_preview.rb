# frozen_string_literal: true

module Ui
  # @display theme admin
  # A labelled run of sidebar entries.
  #
  # - Level: Part of Sidebar
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_sidebar.html.erb
  class SidebarSectionComponentPreview < ViewComponent::Preview
    # A section holding groups and a standalone item.
    # @param label text
    def default(label: "General")
      render_with_template(locals: { label: })
    end
  end
end
