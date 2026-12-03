# frozen_string_literal: true

module Ui
  # @display theme admin
  class FormErrorsComponentPreview < ViewComponent::Preview
    def default
      room = Room.new
      room.errors.add(:name, :blank)
      render(Ui::FormErrorsComponent.new(room))
    end
  end
end
