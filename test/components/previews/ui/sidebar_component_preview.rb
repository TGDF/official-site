# frozen_string_literal: true

module Ui
  # @display theme admin
  # The admin sidebar: the site switcher on top, the navigation, and the running version below.
  # From lg it stays beside the page; below lg only its menu toggle shows, and the toggle opens it.
  #
  # - Level: Component
  # - Kind: Navigation
  # - Used in: app/views/admin/shared/_sidebar.html.erb
  class SidebarComponentPreview < ViewComponent::Preview
    # The sidebar as the admin shows it, with the News group open on its current page. Below lg it
    # hides behind the toggle; open shows it as the toggle does.
    # @param open toggle
    def default(open: false)
      render_with_template(locals: { open: })
    end
  end
end
