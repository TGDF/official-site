# frozen_string_literal: true

module Ui
  # A status message across the page, such as a flash or a form's errors. Alerts and notices announce
  # themselves. The frame is the same for every status; the tone names the status: its tone scope
  # (`data-tone`) tints the quiet surface and text, its icon and urgency are here. Content given to it, such as a list of errors, follows the message.
  class AlertComponent < ViewComponent::Base
    include LooksHelper

    # A status's icon and how urgently assistive technology announces it.
    STATUSES = {
      destructive: { icon: "times-circle", live: "assertive" },
      success: { icon: "check-circle", live: "polite" },
      warning: { icon: "exclamation-triangle", live: "polite" },
      info: { icon: "info-circle", live: "polite" }
    }.freeze
    FLASH_TONES = { "alert" => :destructive, "notice" => :success, "warning" => :warning }.freeze

    def self.for_flash(type, message, **)
      new(tone: FLASH_TONES.fetch(type.to_s, :info), message:, **)
    end

    # It stays until what it reports is fixed; a notice that leaves by itself is a Toast. The caller places it.
    def initialize(message:, tone: :info)
      super()
      @message = message
      @tone = tone
      @status = STATUSES.fetch(tone)
    end

    private

    def part(slot) = look(:alert, slot)
  end
end
