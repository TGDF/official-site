# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  # The title of an admin page, with an optional description, above its content.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: app/views/admin/dashboard/index.html.erb, app/views/admin/indie_spaces/edit.html.erb,
  #   app/views/admin/options/edit.html.erb, app/views/admin/rooms/edit.html.erb, and 2 more
  class PageHeaderComponentPreview < ViewComponent::Preview
    # A title with its description.
    # @param title text
    # A page's description reads at body size; on a surface, as the sign-in's, it is a caption.
    # @param context select {{ DesignSystem.registry.values(:page_header, :context) }}
    def default(title: "Rooms", context: :page)
      render(Ui::PageHeaderComponent.new(title:, description: "Manage every room", context: context.to_sym))
    end

    # A title alone.
    def without_description
      render(Ui::PageHeaderComponent.new(title: "Dashboard"))
    end

    # A title with its description in the front theme, as a shared part shows in each theme.
    # @display theme front
    def front
      render(Ui::PageHeaderComponent.new(title: "Rooms", description: "Manage every room"))
    end
  end
end
