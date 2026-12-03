# frozen_string_literal: true

module Ui
  # @display theme admin
  class FileInputComponentPreview < ViewComponent::Preview
    def default
      render(Ui::FileInputComponent.new(object_name: :speaker, method: :avatar))
    end
  end
end
