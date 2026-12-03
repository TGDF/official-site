# frozen_string_literal: true

module Ui
  class IconComponentPreview < ViewComponent::Preview
    # @param size select { choices: [sm, md, none] }
    def default(name: "edit", size: :sm)
      render(Ui::IconComponent.new(name:, size: size.to_sym))
    end
  end
end
