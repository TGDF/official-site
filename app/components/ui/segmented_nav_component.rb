# frozen_string_literal: true

module Ui
  # Links that switch between views of one page; the current one is marked with aria-current.
  class SegmentedNavComponent < ViewComponent::Base
    renders_many :items, lambda { |href:, current: false, &block|
      link_to(href, class: ITEM, aria: { current: (current ? "page" : nil) }, &block)
    }

    ITEM = "inline-flex items-center justify-center rounded-sm px-3 py-1.5 text-sm font-medium whitespace-nowrap text-muted-foreground transition-all " \
           "hover:bg-accent hover:text-foreground aria-current:shadow-sm #{States::CURRENT} #{States::FOCUS}".freeze

    def initialize(label:)
      super()
      @label = label
    end

    def call
      tag.nav(class: "grid h-10 w-full auto-cols-fr grid-flow-col items-center justify-center rounded-md bg-muted p-1", aria: { label: @label }) do
        safe_join(items)
      end
    end
  end
end
