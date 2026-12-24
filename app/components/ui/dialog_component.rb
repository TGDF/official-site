# frozen_string_literal: true

module Ui
  # A focused task over the page on the ui-sdk Dialog: content under a title, closed by its close
  # button, Escape or a press outside it. Actions on what it holds, such as deleting it, sit beside
  # the close button. It opens as soon as it appears, so a form a turbo-frame loads shows over the
  # page; the dialog controller empties that frame once it closes. The panel is a modal surface over a
  # scrim, as the registry's `dialog` places them.
  class DialogComponent < ViewComponent::Base
    include LooksHelper

    renders_many :actions

    def initialize(title:, close:)
      super()
      @title = title
      @close = close
    end
  end
end
