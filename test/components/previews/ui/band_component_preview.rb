# frozen_string_literal: true

module Ui
  # @display theme front
  class BandComponentPreview < ViewComponent::Preview
    def default
      render(Ui::BandComponent.new(class: "px-4 py-2")) { "Gold Partners" }
    end
  end
end
