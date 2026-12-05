# frozen_string_literal: true

module Ui
  # One entry of a Menu: a ui-sdk menu item drawn as its link, which takes the item's role and keys.
  # ui-sdk marks the entry under the pointer or keyboard focus with data-highlighted; the current
  # entry is marked with aria-current. With `method:` the link submits through Turbo, as a menu
  # item holds one link or button and a form would come between them.
  class MenuItemComponent < ViewComponent::Base
    BASE = "block w-full rounded-control px-3 py-2 text-left text-label #{States::CURRENT} #{States::FOCUS}".freeze
    # The colour of the entry's text and its highlight; current is the same for every variant.
    VARIANTS = {
      default: "text-foreground #{States::HIGHLIGHTED}",
      link: "text-primary data-highlighted:bg-accent data-highlighted:text-primary-hover"
    }.freeze

    def initialize(href:, method: nil, current: false, variant: :default)
      super()
      @href = href
      @method = method
      @current = current
      @variant = variant
    end

    def call
      tag.ui_menu_item("as-child": true) do
        link_to(content, @href, class: "#{BASE} #{VARIANTS.fetch(@variant)}",
                                aria: { current: (@current ? "page" : nil) }, data: { turbo_method: @method })
      end
    end
  end
end
