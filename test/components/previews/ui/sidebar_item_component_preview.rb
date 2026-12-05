# frozen_string_literal: true

module Ui
  # @display theme admin
  # Alias of a small NavItem with its icon, kept for the sidebar's callers; without a link it is a
  # line of information.
  #
  # - Level: Alias of NavItem
  # - Kind: Navigation
  # - Used in: app/components/ui/sidebar_group_component.rb, app/helpers/admin/sidebar_helper.rb, app/views/admin/shared/_sidebar.html.erb
  class SidebarItemComponentPreview < ViewComponent::Preview
    # A link in the navigation, optionally the current page.
    # @param current toggle
    # @param label text
    def default(current: false, label: "總覽")
      render_with_template(locals: { current:, label: })
    end

    # A line of information without a link, such as the running version in the footer.
    def information
      render_with_template
    end
  end
end
