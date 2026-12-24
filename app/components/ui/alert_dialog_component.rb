# frozen_string_literal: true

module Ui
  # Confirms an action on the ui-sdk Alert Dialog: a message, a cancel and a confirm button. The
  # message is the dialog's title part, so it names the dialog, and Cancel comes first, so it takes
  # focus. The confirm-dialog controller fills the message and the confirm label each time Turbo
  # asks. The panel is a narrow modal surface over a scrim, as the registry's `dialog` places them.
  class AlertDialogComponent < ViewComponent::Base
    include LooksHelper

    def initialize(cancel:, confirm:, open: false)
      super()
      @cancel = cancel
      @confirm = confirm
      @open = open
    end
  end
end
