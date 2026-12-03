# frozen_string_literal: true

module Ui
  # A status message across the page, such as a flash. Alerts and notices announce themselves.
  class AlertComponent < ViewComponent::Base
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

    # A dismissible alert sits in the page; a floating one overlays it and cannot be dismissed.
    def initialize(message:, variant: :info, floating: false, auto_dismiss: false)
      super()
      @message = message
      @style = VARIANTS.fetch(variant)
      @floating = floating
      @auto_dismiss = auto_dismiss
    end
  end
end
