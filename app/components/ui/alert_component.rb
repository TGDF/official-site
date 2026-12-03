# frozen_string_literal: true

module Ui
  # A status message across the page, such as a flash. Alerts and notices announce themselves.
  # The variant names the status (its colours, icon and urgency); the mode only places the frame.
  class AlertComponent < ViewComponent::Base
    BASE = "flex items-center justify-between gap-3 rounded-r-md border-l-4 p-4"
    # A dismissible alert sits in the page; a floating one overlays the top of the screen, inset from its edges.
    MODES = {
      inline: nil,
      floating: "fixed inset-x-4 top-4 z-50 mx-auto max-w-md shadow-md"
    }.freeze
    VARIANTS = {
      destructive: { frame: "border-destructive bg-destructive-muted", text: "text-destructive-muted-foreground",
                     icon: "times-circle", icon_color: "text-destructive", live: "assertive" },
      success: { frame: "border-success bg-success-muted", text: "text-success-muted-foreground",
                 icon: "check-circle", icon_color: "text-success", live: "polite" },
      warning: { frame: "border-warning bg-warning-muted", text: "text-warning-muted-foreground",
                 icon: "exclamation-triangle", icon_color: "text-warning", live: "polite" },
      info: { frame: "border-info bg-info-muted", text: "text-info-muted-foreground",
              icon: "info-circle", icon_color: "text-info", live: "polite" }
    }.freeze
    FLASH_VARIANTS = { "alert" => :destructive, "notice" => :success, "warning" => :warning }.freeze

    def self.for_flash(type, message, **)
      new(variant: FLASH_VARIANTS.fetch(type.to_s, :info), message:, **)
    end

    # A floating alert cannot be dismissed; an inline one may dismiss itself after a while.
    def initialize(message:, variant: :info, floating: false, auto_dismiss: false)
      super()
      @message = message
      @style = VARIANTS.fetch(variant)
      @floating = floating
      @auto_dismiss = auto_dismiss
    end

    def root_class
      class_names(BASE, MODES.fetch(@floating ? :floating : :inline), @style[:frame])
    end

    def dismiss_class
      class_names("shrink-0 rounded-md text-subtle-foreground hover:text-muted-foreground-hover", States::FOCUS)
    end
  end
end
