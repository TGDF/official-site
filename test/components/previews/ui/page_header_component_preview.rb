# frozen_string_literal: true

module Ui
  # @display theme admin
  # The title of an admin page, with an optional description, above its content.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/views/admin/dashboard/index.html.erb, app/views/admin/indie_spaces/edit.html.erb,
  #   app/views/admin/options/edit.html.erb, app/views/admin/rooms/edit.html.erb, and 2 more
  class PageHeaderComponentPreview < ViewComponent::Preview
    # A title with its description.
    # @param title text
    # @param description_role select {{ %i[body caption] }}
    def default(title: "Rooms", description_role: :body)
      render(Ui::PageHeaderComponent.new(title:, description: "Manage every room", description_role: description_role.to_sym))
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
