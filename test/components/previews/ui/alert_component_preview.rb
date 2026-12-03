# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A status message across the page, such as a flash.
  #
  # - Level: Element
  # - Kind: Status
  # - Used in: `app/views/admin/shared/_flash_messages.html.erb`, `app/views/layouts/admin_login.html.erb`
  class AlertComponentPreview < ViewComponent::Preview
    # A dismissible alert in the page, as the admin's flash messages.
    # @param variant select {{ Ui::AlertComponent::VARIANTS.keys }}
    # @param message text
    # @param floating toggle
    def default(variant: :info, message: "Changes appear on the site after saving.", floating: false)
      render(Ui::AlertComponent.new(variant: variant.to_sym, message:, floating:))
    end

    # A floating alert over the page without a dismiss button, as on the sign-in page.
    def floating
      render(Ui::AlertComponent.new(variant: :destructive, message: "Invalid email or password.", floating: true))
    end
  end
end
