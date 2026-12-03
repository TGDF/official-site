# frozen_string_literal: true

module Ui
  # @display theme admin
  # The fixed admin sidebar: the site switcher on top, the navigation, and the running version below.
  #
  # - Level: Component
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_sidebar.html.erb
  class SidebarComponentPreview < ViewComponent::Preview
    # The sidebar as the admin shows it, with the News group open on its current page.
    def default
      render_with_template
    end
  end
end
