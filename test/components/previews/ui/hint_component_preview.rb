# frozen_string_literal: true

module Ui
  # @display theme admin
  class HintComponentPreview < ViewComponent::Preview
    # @param size select { choices: [sm, xs] }
    def default(size: :sm)
      render(Ui::HintComponent.new(size: size.to_sym)) { "Leave blank to keep the current password" }
    end
  end
end
