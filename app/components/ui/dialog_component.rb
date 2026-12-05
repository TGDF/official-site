# frozen_string_literal: true

module Ui
  # A modal holding content under a title, closed by its close button, Escape or a click outside
  # it. Actions on what it holds, such as deleting it, sit beside the close button. The dialog controller opens it as soon as it appears, so a form a turbo-frame loads shows as
  # a modal over the page; closing it empties that frame.
  class DialogComponent < ViewComponent::Base
    # The native dialog centres itself and dims the page behind it.
    PANEL = "m-auto w-full rounded-lg border border-border bg-popover p-6 text-foreground shadow-lg backdrop:bg-foreground/50"

    renders_many :actions

    def initialize(title:, close:)
      super()
      @title = title
      @close = close
    end

    private

    def title_id
      @title_id ||= "dialog-title-#{object_id}"
    end
  end
end
