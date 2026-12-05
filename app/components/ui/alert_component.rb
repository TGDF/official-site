# frozen_string_literal: true

module Ui
  # A status message across the page, such as a flash or a form's errors. Alerts and notices announce
  # themselves. The frame is the same for every status; the variant names the status (its quiet
  # surface and text colour in the registry's `alert`, its icon and urgency here), and the mode only
  # places the frame. Content given to it, such as a list of errors, follows the message.
  class AlertComponent < ViewComponent::Base
    include LooksHelper

    # A status's icon and how urgently assistive technology announces it.
    STATUSES = {
      destructive: { icon: "times-circle", live: "assertive" },
      success: { icon: "check-circle", live: "polite" },
      warning: { icon: "exclamation-triangle", live: "polite" },
      info: { icon: "info-circle", live: "polite" }
    }.freeze
    FLASH_VARIANTS = { "alert" => :destructive, "notice" => :success, "warning" => :warning }.freeze

    def self.for_flash(type, message, **)
      new(variant: FLASH_VARIANTS.fetch(type.to_s, :info), message:, **)
    end

    # It stays until what it reports is fixed; a notice that leaves by itself is a Toast. An inline
    # alert spans the page under the topbar; a floating one overlays the top of the screen.
    def initialize(message:, variant: :info, mode: :inline)
      super()
      @message = message
      @variant = variant
      @status = STATUSES.fetch(variant)
      @mode = mode
    end

    private

    def part(slot) = look(:alert, slot, variant: @variant, mode: @mode)
  end
end
