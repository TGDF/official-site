# frozen_string_literal: true

module Ui
  # @display theme admin
  class ButtonComponentPreview < ViewComponent::Preview
    # @param variant select { choices: [primary, block, outline, ghost, ghost_destructive, solid, pill] }
    def default(variant: :primary)
      render(Ui::ButtonComponent.new(variant: variant.to_sym)) { "Save" }
    end

    def with_icon
      render(Ui::ButtonComponent.new(variant: :ghost, icon: "edit", href: "#")) { "Edit" }
    end

    def disabled
      render(Ui::ButtonComponent.new(disabled: true)) { "Save" }
    end

    # @display theme front
    def pill
      render(Ui::ButtonComponent.new(variant: :pill, href: "#")) { "Buy now" }
    end
  end
end
