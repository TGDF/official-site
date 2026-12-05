# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # @display theme admin
  # The admin sidebar on ui-sdk Collapsible: the site switcher on top, the navigation, and the running
  # version below, on a flat card ruled off from the page. From lg it stays beside the page; below lg
  # only its menu toggle shows, and the toggle opens it.
  #
  # - Level: Organism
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
