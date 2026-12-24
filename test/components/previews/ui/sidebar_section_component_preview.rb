# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display max_width 288px
  # A labelled run of sidebar entries under a muted caption, spaced from its siblings by the Sidebar's
  # navigation.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: app/views/admin/shared/_sidebar.html.erb
  class SidebarSectionComponentPreview < ViewComponent::Preview
    # A section holding groups and a standalone item.
    # @param label text
    def default(label: "一般")
      render_with_template(locals: { label: })
    end
  end
end
