# frozen_string_literal: true

module Ui
  # @display theme admin
  class AlertComponentPreview < ViewComponent::Preview
    # @param type select { choices: [alert, notice, warning, info] }
    def default(type: "notice")
      render(Ui::AlertComponent.for_flash(type, "The record was saved."))
    end

    def floating
      render(Ui::AlertComponent.for_flash("alert", "Invalid email or password.", floating: true))
    end
  end
end
