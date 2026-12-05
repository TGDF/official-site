# frozen_string_literal: true

module Ui
  # A short label on a record, such as a session's language or tag. It flows in the text and never
  # breaks inside itself.
  class BadgeComponent < ViewComponent::Base
    include LooksHelper

    def initialize(variant: :primary, **html)
      super()
      @variant = variant
      @html = html
    end

    def call
      tag.span(content, **@html, class: look(:badge, variant: @variant, class: @html[:class]))
    end
  end
end
