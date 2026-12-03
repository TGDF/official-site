# frozen_string_literal: true

module Ui
  # @display theme admin
  class CheckboxComponentPreview < ViewComponent::Preview
    def default
      render(Ui::CheckboxComponent.new(object_name: :agenda_time, method: :single))
    end
  end
end
