# frozen_string_literal: true

module Ui
  # @display theme admin
  class CardComponentPreview < ViewComponent::Preview
    def default
      render(Ui::CardComponent.new(title: "Rooms", description: "Manage every room")) { "Content" }
    end

    def without_title
      render(Ui::CardComponent.new) { "Content" }
    end
  end
end
