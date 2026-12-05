# frozen_string_literal: true

module Ui
  # A status message across the page, such as a flash or a form's errors. Alerts and notices announce
  # themselves. The variant names the status (its colours, icon and urgency); the mode only places the
  # frame. Content given to it, such as a list of errors, follows the message.
  class AlertComponent < ViewComponent::Base
    BASE = "flex items-center justify-between gap-3 border-l-4 p-4"
    # An inline alert spans the page under the topbar; a floating one overlays the top of the screen, inset from its edges.
    MODES = {
      inline: nil,
      floating: "fixed inset-x-4 top-4 z-50 mx-auto max-w-md rounded-r-md shadow-md"
    }.freeze
    VARIANTS = {
      destructive: { frame: "border-destructive bg-destructive-muted", text: "text-destructive-muted-foreground",
                     icon: "times-circle", live: "assertive" },
      success: { frame: "border-success bg-success-muted", text: "text-success-muted-foreground",
                 icon: "check-circle", live: "polite" },
      warning: { frame: "border-warning bg-warning-muted", text: "text-warning-muted-foreground",
                 icon: "exclamation-triangle", live: "polite" },
      info: { frame: "border-info bg-info-muted", text: "text-info-muted-foreground",
              icon: "info-circle", live: "polite" }
    }.freeze
    FLASH_VARIANTS = { "alert" => :destructive, "notice" => :success, "warning" => :warning }.freeze

    def self.for_flash(type, message, **)
      new(variant: FLASH_VARIANTS.fetch(type.to_s, :info), message:, **)
    end

    # A floating alert cannot be dismissed; an inline one may dismiss itself after a while, unless it
    # stays until what it reports is fixed.
    def initialize(message:, variant: :info, mode: :inline, auto_dismiss: false, dismissible: true)
      super()
      @message = message
      @variant = variant
      @style = VARIANTS.fetch(variant)
      @mode = mode
      @auto_dismiss = auto_dismiss
      @dismissible = dismissible
    end

    def root_class
      class_names(BASE, MODES.fetch(@mode), @style[:frame])
    end

    def floating?
      @mode == :floating
    end

    def dismissible?
      @dismissible && !floating?
    end

    def dismiss_class
      class_names("shrink-0 rounded-md text-subtle-foreground hover:text-muted-foreground-hover", States::FOCUS)
    end
  end
end
