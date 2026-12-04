# frozen_string_literal: true

module Ui
  # A modal that asks to confirm an action: a message, a cancel and a confirm button. The
  # confirm-dialog controller fills the message and the confirm label each time Turbo asks,
  # and resolves with the button that closed it.
  class AlertDialogComponent < ViewComponent::Base
    # The native dialog centres itself and dims the page behind it.
    PANEL = "m-auto w-full max-w-md rounded-lg border border-border bg-popover p-6 text-foreground shadow-lg backdrop:bg-foreground/50"

    def initialize(cancel:, confirm:, open: false)
      super()
      @cancel = cancel
      @confirm = confirm
      @open = open
    end

    private

    def message_id
      @message_id ||= "alert-dialog-message-#{object_id}"
    end
  end
end
