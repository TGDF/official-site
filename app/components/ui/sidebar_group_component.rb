# frozen_string_literal: true

module Ui
  # A sidebar entry that expands to its items; it starts open when one of them is current.
  # A closed group hides its items, so Tab skips them.
  class SidebarGroupComponent < ViewComponent::Base
    BUTTON = "flex w-full cursor-pointer items-center justify-between rounded-md px-2.5 py-1.5 text-muted-foreground " \
             "hover:bg-accent hover:text-accent-foreground #{States::FOCUS}".freeze

    # An item is current when `current:` says so; without it, `current_page` decides from its href.
    renders_many :items, lambda { |href:, icon:, current: @current_page.call(href)|
      Ui::SidebarItemComponent.new(href:, icon:, current:)
    }

    # current_page: a callable that answers whether a path is the page being shown.
    def initialize(id:, label:, icon:, current_page: ->(_path) { false })
      super()
      @id = id
      @label = label
      @icon = icon
      @current_page = current_page
    end

    private

    def open?
      items.any?(&:current?)
    end
  end
end
