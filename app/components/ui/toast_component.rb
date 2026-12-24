# frozen_string_literal: true

module Ui
  # The page's flash messages as ui-sdk Toasts in the top corner of the screen. Each toast is a
  # floating surface (the registry's `toast.card`) holding the status's icon, the message and a dismiss
  # Button. A notice leaves by itself after a while; any other message stays until it is dismissed.
  # Errors are announced at once, the rest politely. The toast controller hands the messages to the region and keeps the
  # icon of each toast's status.
  class ToastComponent < ViewComponent::Base
    include LooksHelper

    # A flash type's ui-sdk toast type, and the Alert variant whose icon shows it.
    TYPES = { "notice" => :success, "alert" => :error, "warning" => :warning }.freeze
    ICONS = { success: :success, error: :destructive, warning: :warning, info: :info }.freeze
    TIMED = %i[success].freeze

    def initialize(flash:)
      super()
      @flash = flash
    end

    private

    def messages
      @flash.map do |type, message|
        toast_type = TYPES.fetch(type.to_s, :info)
        { type: toast_type, title: message, timed: TIMED.include?(toast_type) }
      end
    end

    # The icon of one status, which the toast controller keeps on a toast of that type only.
    def icon(type, variant)
      tag.span(render(Ui::IconComponent.new(name: Ui::AlertComponent::STATUSES.fetch(variant)[:icon], size: :lg, tone: variant)),
               class: "contents", data: { toast_type: type })
    end
  end
end
