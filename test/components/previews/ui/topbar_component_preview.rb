# frozen_string_literal: true

module Ui
  # @display theme admin
  class TopbarComponentPreview < ViewComponent::Preview
    def default
      render(Ui::TopbarComponent.new) { "Account" }
    end
  end
end
