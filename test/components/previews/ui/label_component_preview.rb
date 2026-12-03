# frozen_string_literal: true

module Ui
  # @display theme admin
  class LabelComponentPreview < ViewComponent::Preview
    # @param placement select { choices: [stacked, inline] }
    def default(placement: :stacked)
      render(Ui::LabelComponent.new(object_name: :room, method: :name, text: "Name", placement: placement.to_sym))
    end
  end
end
