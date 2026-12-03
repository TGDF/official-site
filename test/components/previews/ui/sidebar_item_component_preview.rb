# frozen_string_literal: true

module Ui
  # @display theme admin
  class SidebarItemComponentPreview < ViewComponent::Preview
    # @param current toggle
    def default(current: false)
      render(Ui::SidebarItemComponent.new(href: "#", icon: "tachometer", current:)) { "Dashboard" }
    end

    def information
      render(Ui::SidebarItemComponent.new(icon: "info-circle")) { "Version dev" }
    end
  end
end
