# frozen_string_literal: true

module Ui
  # A short grey label on a record, such as a session's language or tag; it says what the record is, never
  # its status, which is a StatusIndicator. It never breaks inside itself, and
  # its height is fixed, so Chinese and Latin labels stand level in any font.
  class BadgeComponent < ViewComponent::Base
    include LooksHelper

    def initialize(**html)
      super()
      @html = html
    end

    def call
      tag.span(content, **@html, class: look(:badge, class: @html[:class]))
    end
  end
end
