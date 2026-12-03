# frozen_string_literal: true

module Ui
  # A short label on a record, such as a session's language or tag. It flows in the text.
  class BadgeComponent < ViewComponent::Base
    BASE = "inline rounded px-1 text-sm"
    VARIANTS = {
      primary: "bg-primary text-primary-foreground",
      info: "bg-info text-info-foreground"
    }.freeze

    def initialize(variant: :primary)
      super()
      @variant = variant
    end

    def call
      tag.span(content, class: class_names(BASE, VARIANTS.fetch(@variant)))
    end
  end
end
