# frozen_string_literal: true

module Ui
  # A link or button in a menu. The current entry is marked with aria-current.
  class MenuItemComponent < ViewComponent::Base
    VARIANTS = {
      default: "text-foreground hover:bg-muted aria-current:bg-accent aria-current:font-medium aria-current:text-accent-foreground aria-current:hover:bg-accent",
      link: "text-primary hover:bg-accent hover:text-link-hover"
    }.freeze
    BASE = "block rounded-md px-3 py-2 text-sm"

    def initialize(href:, method: nil, current: false, variant: :default)
      super()
      @href = href
      @method = method
      @current = current
      @variant = variant
    end

    def call
      classes = "#{BASE} #{VARIANTS.fetch(@variant)}"
      if @method
        button_to(@href, method: @method, class: "#{classes} w-full cursor-pointer text-left") { content }
      else
        link_to(content, @href, class: classes, aria: { current: (@current ? "page" : nil) })
      end
    end
  end
end
