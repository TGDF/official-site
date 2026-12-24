# frozen_string_literal: true

module Ui
  # @logical_path molecules
  #
  # A status that stays on the page until it is fixed, such as a form's errors: one frame for every
  # status, on the status's quiet surface. A notice that leaves by itself is a Toast.
  #
  # - Level: Molecule
  # - Kind: Status
  # - Used in: `app/views/layouts/admin_login.html.erb`, `app/components/ui/form_errors_component.html.erb`
  class AlertComponentPreview < ViewComponent::Preview
    # An alert of each status.
    # @param tone select {{ Ui::AlertComponent::STATUSES.keys }}
    # @param message text
    def default(tone: :info, message: "儲存後內容會出現在網站上。")
      render(Ui::AlertComponent.new(tone: tone.to_sym, message:))
    end
  end
end
