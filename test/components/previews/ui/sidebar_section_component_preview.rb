# frozen_string_literal: true

module Ui
  # @display theme admin
  class SidebarSectionComponentPreview < ViewComponent::Preview
    def default
      render(Ui::SidebarSectionComponent.new(label: "General")) { "Items" }
    end
  end
end
