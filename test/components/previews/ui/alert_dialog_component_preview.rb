# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # @display theme admin
  #
  # Confirms an action before it runs, on ui-sdk Alert Dialog. The admin layout holds one, and the
  # confirm-dialog controller opens it for every button with `confirm:`, filling the message and the
  # confirm label from the button that was pressed.
  #
  # - Level: Organism
  # - Kind: Dialogs
  # - Used in: app/views/layouts/admin.html.erb
  class AlertDialogComponentPreview < ViewComponent::Preview
    # The dialog as a table row's delete opens it, opened here through `open:`.
    # @param message text
    # @param confirm text
    # @param open toggle
    def default(message: "確定要刪除嗎？", confirm: "刪除", open: true)
      render(Ui::AlertDialogComponent.new(cancel: "取消", confirm:, open:)) { message }
    end
  end
end
