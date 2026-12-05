# frozen_string_literal: true

module Ui
  # A link or button in a menu. The current entry is marked with aria-current.
  class MenuItemComponent < ViewComponent::Base
    BASE = "block w-full rounded-control px-3 py-2 text-left text-label #{States::CURRENT} #{States::FOCUS}".freeze
    # The colour of the entry's text and its hover; current is the same for every variant.
    VARIANTS = {
      default: "text-foreground #{States::HOVER}",
      link: "text-primary hover:bg-accent hover:text-primary-hover"
    }.freeze

    def initialize(href:, method: nil, current: false, variant: :default)
      super()
      @href = href
      @method = method
      @current = current
      @variant = variant
    end

    def call
      if @method
        button_to(@href, method: @method, class: "#{classes} cursor-pointer") { content }
      else
        link_to(content, @href, class: classes, aria: { current: (@current ? "page" : nil) })
      end
    end

    private

    def classes
      "#{BASE} #{VARIANTS.fetch(@variant)}"
    end
  end
end
