# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A status message across the page, such as a flash or a form's errors: one frame for every status,
  # on the status's quiet surface.
  #
  # - Level: Atom
  # - Kind: Status
  # - Used in: `app/views/admin/shared/_flash_messages.html.erb`, `app/views/layouts/admin_login.html.erb`,
  #   `app/components/ui/form_errors_component.html.erb`
  class AlertComponentPreview < ViewComponent::Preview
    # A dismissible alert in the page, as the admin's flash messages; floating, it overlays the page.
    # @param variant select {{ Ui::AlertComponent::VARIANTS.keys }}
    # @param mode select {{ Ui::AlertComponent::MODES.keys }}
    # @param message text
    def default(variant: :info, mode: :inline, message: "儲存後內容會出現在網站上。")
      render(Ui::AlertComponent.new(variant: variant.to_sym, message:, mode: mode.to_sym))
    end

    # A floating alert over the page without a dismiss button, as on the sign-in page.
    def floating
      render(Ui::AlertComponent.new(variant: :destructive, message: "Invalid Email or password.", mode: :floating))
    end

    # The alert in the front theme, which takes the front's surface and shape values.
    # @display theme front
    # @param variant select {{ Ui::AlertComponent::VARIANTS.keys }}
    def front(variant: :success)
      render(Ui::AlertComponent.new(variant: variant.to_sym, message: "已送出。", dismissible: false))
    end
  end
end
