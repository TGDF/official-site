# frozen_string_literal: true

module Ui
  # @display theme admin
  class DropdownMenuComponentPreview < ViewComponent::Preview
    def default
      render(Ui::DropdownMenuComponent.new(label: "Account")) do |menu|
        menu.with_trigger { "Account" }
        menu.with_header { render(Ui::MenuHeaderComponent.new) { "admin@example.com" } }
        menu.with_footer_item(href: "#") { "Profile" }
      end
    end

    def site_switcher
      render(Ui::DropdownMenuComponent.new(align: :start)) do |menu|
        menu.with_trigger { "2026" }
        menu.with_item(href: "#", current: true) { "2026" }
        menu.with_item(href: "#") { "2025" }
        menu.with_footer_item(href: "#", variant: :link) { "View all sites" }
      end
    end
  end
end
