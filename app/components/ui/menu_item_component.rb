# frozen_string_literal: true

module Ui
  # A link or button in a menu. The current entry is marked with aria-current.
  class MenuItemComponent < ViewComponent::Base
    BASE = "block w-full rounded-md px-3 py-2 text-left text-sm hover:bg-muted aria-current:font-medium " \
           "#{States::CURRENT} #{States::FOCUS}".freeze
    # The colour of the entry's text; hover and current are the same for every variant.
    VARIANTS = {
      default: "text-foreground",
      link: "text-primary hover:text-primary-hover"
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
