# frozen_string_literal: true

module Ui
  # @display theme front
  class NavItemComponentPreview < ViewComponent::Preview
    # @param button toggle
    def default(button: false)
      render(Ui::NavItemComponent.new(name: "講者", path: "/speakers", button:))
    end
  end
end
