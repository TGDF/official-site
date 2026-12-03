# frozen_string_literal: true

module Ui
  # @display theme admin
  class BrandMarkComponentPreview < ViewComponent::Preview
    def default
      render(Ui::BrandMarkComponent.new)
    end
  end
end
