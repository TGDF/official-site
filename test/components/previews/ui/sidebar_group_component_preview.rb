# frozen_string_literal: true

module Ui
  # @display theme admin
  class SidebarGroupComponentPreview < ViewComponent::Preview
    def default
      render(Ui::SidebarGroupComponent.new(id: "news-submenu", label: "News", icon: "newspaper-o")) do |group|
        group.with_item(href: "#", icon: "list") { "List" }
        group.with_item(href: "#", icon: "plus") { "New" }
      end
    end
  end
end
