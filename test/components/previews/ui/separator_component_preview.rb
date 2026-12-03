# frozen_string_literal: true

module Ui
  # @display theme front
  class SeparatorComponentPreview < ViewComponent::Preview
    def default
      render(Ui::SeparatorComponent.new(class: "my-4"))
    end
  end
end
