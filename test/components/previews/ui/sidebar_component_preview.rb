# frozen_string_literal: true

module Ui
  # Sections, groups and items of the admin sidebar.
  # @display theme admin
  class SidebarComponentPreview < ViewComponent::Preview
    def default
      render_with_template
    end
  end
end
