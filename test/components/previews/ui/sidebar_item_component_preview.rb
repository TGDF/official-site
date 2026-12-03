# frozen_string_literal: true

module Ui
  # @display theme admin
  # A sidebar link with its icon, marked when it leads to the current page; without a link it is a line of information.
  #
  # - Level: Part of Sidebar
  # - Kind: Actions
  # - Used in: app/components/ui/sidebar_group_component.rb, app/helpers/admin/sidebar_helper.rb, app/views/admin/shared/_sidebar.html.erb
  class SidebarItemComponentPreview < ViewComponent::Preview
    # A link in the navigation, optionally the current page.
    # @param current toggle
    # @param label text
    def default(current: false, label: "Dashboard")
      render_with_template(locals: { current:, label: })
    end

    # A line of information without a link, such as the running version in the footer.
    def information
      render_with_template
    end
  end
end
