# frozen_string_literal: true

module Ui
  # @display theme admin
  class SelectComponentPreview < ViewComponent::Preview
    def default
      render(Ui::SelectComponent.new(object_name: :agenda, method: :language, choices: %w[ZH EN], options: { include_blank: true }))
    end
  end
end
