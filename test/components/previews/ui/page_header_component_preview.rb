# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # The title of an admin page, with an optional description and count, and its actions at the end
  # of the row.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: app/views/admin/dashboard/index.html.erb, app/views/admin/indie_spaces/edit.html.erb,
  #   app/views/admin/options/edit.html.erb, app/views/admin/rooms/edit.html.erb, and 2 more
  class PageHeaderComponentPreview < ViewComponent::Preview
    # A title with its description.
    # @param title text
    def default(title: "Rooms")
      render(Ui::PageHeaderComponent.new(title:, description: "Manage every room"))
    end

    # A list's title, with how many records it holds and its action.
    def with_actions
      render(Ui::PageHeaderComponent.new(title: "Rooms", count: 12)) { |header| header.with_action(icon: "plus", href: "#") { "New" } }
    end

    # A title alone.
    def without_description
      render(Ui::PageHeaderComponent.new(title: "Dashboard"))
    end
  end
end
