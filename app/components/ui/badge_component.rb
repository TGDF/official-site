# frozen_string_literal: true

module Ui
  # A short label on a record, such as a session's language or tag.
  class BadgeComponent < ViewComponent::Base
    VARIANTS = {
      primary: "bg-primary text-primary-foreground",
      info: "bg-info text-info-foreground"
    }.freeze

    def initialize(variant: :primary)
      super()
      @variant = variant
    end

    def call
      tag.span(content, class: "rounded px-1 text-sm #{VARIANTS.fetch(@variant)}")
    end
  end
end
