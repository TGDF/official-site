# frozen_string_literal: true

module Ui
  # A status message across the page, such as a flash or a form's errors. Alerts and notices announce
  # themselves. The frame is the same for every status; the variant names the status (its quiet
  # surface, text colour, icon and urgency), and the mode only places the frame. Content given to it,
  # such as a list of errors, follows the message.
  class AlertComponent < ViewComponent::Base
    BASE = "flex items-center justify-between gap-3 rounded-surface border border-border p-4"
    # An inline alert spans the page under the topbar; a floating one overlays the top of the screen, inset from its edges.
    MODES = {
      inline: nil,
      floating: "fixed inset-x-4 top-4 z-overlay mx-auto max-w-md shadow-floating"
    }.freeze
    VARIANTS = {
      destructive: { frame: "bg-destructive-muted", text: "text-destructive-muted-foreground",
                     icon: "times-circle", live: "assertive" },
      success: { frame: "bg-success-muted", text: "text-success-muted-foreground",
                 icon: "check-circle", live: "polite" },
      warning: { frame: "bg-warning-muted", text: "text-warning-muted-foreground",
                 icon: "exclamation-triangle", live: "polite" },
      info: { frame: "bg-info-muted", text: "text-info-muted-foreground",
              icon: "info-circle", live: "polite" }
    }.freeze
    FLASH_VARIANTS = { "alert" => :destructive, "notice" => :success, "warning" => :warning }.freeze

    def self.for_flash(type, message, **)
      new(variant: FLASH_VARIANTS.fetch(type.to_s, :info), message:, **)
    end

    # It stays until what it reports is fixed; a notice that leaves by itself is a Toast.
    def initialize(message:, variant: :info, mode: :inline)
      super()
      @message = message
      @variant = variant
      @style = VARIANTS.fetch(variant)
      @mode = mode
    end

    def root_class
      class_names(BASE, MODES.fetch(@mode), @style[:frame])
    end
  end
end
