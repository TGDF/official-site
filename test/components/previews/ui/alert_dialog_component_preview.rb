# frozen_string_literal: true

module Ui
  # @display theme admin
  #
  # A modal that asks to confirm an action before it runs. The admin layout holds one, and the
  # confirm-dialog controller opens it for every button with `confirm:`, filling the message and the
  # confirm label from the button that was pressed.
  #
  # - Level: Component
  # - Kind: Dialogs
  # - Used in: app/views/layouts/admin.html.erb
  class AlertDialogComponentPreview < ViewComponent::Preview
    # The dialog as a table row's delete opens it. Opened here through `open:`, so it shows in place
    # without the page behind it dimmed.
    # @param message text
    # @param confirm text
    # @param open toggle
    def default(message: "確定要刪除嗎？", confirm: "刪除", open: true)
      render(Ui::AlertDialogComponent.new(cancel: "取消", confirm:, open:)) { message }
    end
  end
end
