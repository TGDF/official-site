# frozen_string_literal: true

module Ui
  # @display theme admin
  class MenuItemComponentPreview < ViewComponent::Preview
    # @param variant select { choices: [default, link] }
    # @param current toggle
    def default(variant: :default, current: false)
      render(Ui::MenuItemComponent.new(href: "#", variant: variant.to_sym, current:)) { "Profile" }
    end
  end
end
