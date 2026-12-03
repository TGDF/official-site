# frozen_string_literal: true

module Ui
  # A sidebar link with its icon; the link to the current page is marked with aria-current.
  # Without a link it is a line of information, such as the running version.
  class SidebarItemComponent < ViewComponent::Base
    def initialize(icon:, href: nil, current: false)
      super()
      @href = href
      @icon = icon
      @current = current
    end

    def current?
      @current
    end

    def call
      return tag.div(label, class: "flex items-center gap-2.5 px-2.5 py-1.5 text-muted-foreground") unless @href

      link_to(@href, class: "flex items-center gap-2.5 rounded-md px-2.5 py-1.5 text-muted-foreground hover:bg-accent hover:text-accent-foreground aria-current:bg-accent aria-current:text-accent-foreground",
                     aria: { current: (@current ? "page" : nil) }) { label }
    end

    private

    def label
      safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(content, class: "text-sm") ])
    end
  end
end
