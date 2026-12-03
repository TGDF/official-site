# frozen_string_literal: true

module Ui
  # A sidebar link with its icon; the link to the current page is marked with aria-current.
  class SidebarItemComponent < ViewComponent::Base
    def initialize(href:, icon:, current: false)
      super()
      @href = href
      @icon = icon
      @current = current
    end

    def current?
      @current
    end

    def call
      link_to(@href, class: "flex items-center gap-2.5 rounded-md px-2.5 py-1.5 text-muted-foreground hover:bg-accent hover:text-accent-foreground aria-current:bg-accent aria-current:text-accent-foreground",
                     aria: { current: (@current ? "page" : nil) }) do
        safe_join([ tag.i(class: "fa fa-#{@icon} h-4 w-4", aria: { hidden: true }), tag.span(content, class: "text-sm") ])
      end
    end
  end
end
