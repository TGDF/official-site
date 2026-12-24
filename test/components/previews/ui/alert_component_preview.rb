# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme admin
  #
  # A status that stays on the page until it is fixed, such as a form's errors: one frame for every
  # status, on the status's quiet surface. A notice that leaves by itself is a Toast.
  #
  # - Level: Atom
  # - Kind: Status
  # - Used in: `app/views/layouts/admin_login.html.erb`, `app/components/ui/form_errors_component.html.erb`
  class AlertComponentPreview < ViewComponent::Preview
    # An alert in the page; floating, it overlays the page.
    # @param variant select {{ Ui::AlertComponent::STATUSES.keys }}
    # @param mode select {{ DesignSystem.registry.values(:alert, :mode) }}
    # @param message text
    def default(variant: :info, mode: :inline, message: "儲存後內容會出現在網站上。")
      render(Ui::AlertComponent.new(variant: variant.to_sym, message:, mode: mode.to_sym))
    end

    # A floating alert over the page, as on the sign-in page.
    def floating
      render(Ui::AlertComponent.new(variant: :destructive, message: "Invalid Email or password.", mode: :floating))
    end

    # The alert in the front theme, which takes the front's surface and shape values.
    # @display theme front
    # @param variant select {{ Ui::AlertComponent::STATUSES.keys }}
    def front(variant: :success)
      render(Ui::AlertComponent.new(variant: variant.to_sym, message: "已送出。"))
    end
  end
end
