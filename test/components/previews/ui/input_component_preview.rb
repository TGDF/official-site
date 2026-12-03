# frozen_string_literal: true

module Ui
  # @display theme admin
  class InputComponentPreview < ViewComponent::Preview
    # @param as select { choices: [text_field, email_field, password_field, number_field, date_field, text_area] }
    def default(as: :text_field)
      render(Ui::InputComponent.new(object_name: :room, method: :name, as: as.to_sym, placeholder: "Room name"))
    end
  end
end
