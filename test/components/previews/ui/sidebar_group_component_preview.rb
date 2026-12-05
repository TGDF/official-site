# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  # NavGroup: a sidebar entry that expands to the pages of one feature on ui-sdk Collapsible; it starts open
  # when one of them is current, and a closed group keeps its items out of the Tab order.
  #
  # - Level: Molecule
  # - Kind: Navigation
  # - Used in: app/helpers/admin/sidebar_helper.rb, app/views/admin/shared/_sidebar.html.erb
  class SidebarGroupComponentPreview < ViewComponent::Preview
    # Closed: none of its items is the current page, so its items are hidden.
    # @param label text
    def default(label: "新聞")
      render_with_template(locals: { label: })
    end

    # Open: one of its items is the current page.
    def open
      render_with_template
    end

    # Open, in the front theme, as a shared part shows in each theme.
    # @display theme front
    def front
      render_with_template(template: "ui/sidebar_group_component_preview/open")
    end
  end
end
