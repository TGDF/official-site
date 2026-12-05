# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  # The page's flash messages as ui-sdk Toasts in the top corner of the screen: a floating card with the
  # status's icon, the message and a dismiss button. A notice leaves by itself; any other message stays
  # until it is dismissed. The toasts show once the admin script runs.
  #
  # - Level: Molecule
  # - Kind: Status
  # - Used in: app/views/layouts/admin.html.erb
  class ToastComponentPreview < ViewComponent::Preview
    # One message of the given flash type, as a redirect after a save or a refusal leaves it.
    # @param type select [notice, alert, warning, info]
    # @param message text
    def default(type: "notice", message: "已儲存。")
      render(Ui::ToastComponent.new(flash: { type => message }))
    end

    # The toast in the front theme, as a shared part shows in each theme.
    # @display theme front
    def front
      render(Ui::ToastComponent.new(flash: { "notice" => "已送出。" }))
    end
  end
end
