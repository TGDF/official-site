# frozen_string_literal: true

module Ui
  # @display theme admin
  class MenuHeaderComponentPreview < ViewComponent::Preview
    def default
      render(Ui::MenuHeaderComponent.new) { "admin@example.com" }
    end
  end
end
