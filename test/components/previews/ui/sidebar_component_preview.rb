# frozen_string_literal: true

module Ui
  # Sections, groups and items of the admin sidebar.
  # @display theme admin
  class SidebarComponentPreview < ViewComponent::Preview
    def default
      render_with_template
    end

    def frame
      render(Ui::SidebarComponent.new) do |sidebar|
        sidebar.with_header { render(Ui::BrandMarkComponent.new) }
        sidebar.with_footer { render(Ui::SidebarItemComponent.new(icon: "info-circle")) { "Version dev" } }
        tag.nav("Navigation", class: "flex-1 px-3 pt-3")
      end
    end
  end
end
