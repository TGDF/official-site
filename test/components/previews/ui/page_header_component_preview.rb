# frozen_string_literal: true

module Ui
  # @display theme admin
  class PageHeaderComponentPreview < ViewComponent::Preview
    def default
      render(Ui::PageHeaderComponent.new(title: "Rooms", description: "Manage every room"))
    end
  end
end
