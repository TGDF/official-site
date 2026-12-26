# frozen_string_literal: true

module Ui
  # NavGroup: navigation entries under one that expands them and looks like any other, on ui-sdk
  # Collapsible. It starts open when one of its items is current. A closed group hides its items, so Tab skips them.
  # The server writes the open state ui-sdk keeps on the root, and the panel shows from it, so the page
  # shows the state before the script upgrades the group; ui-sdk then hides a closed panel. The
  # caret turns while the group is open.
  class SidebarGroupComponent < ViewComponent::Base
    include LooksHelper

    # An item is current when `current:` says so; without it, `current_page` decides from its href.
    renders_many :items, lambda { |href:, icon:, current: @current_page.call(href), &name|
      Ui::NavItemComponent.new(name: name.call, path: href, icon:, current:, size: :sm)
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
