# frozen_string_literal: true

module Ui
  # One entry of a Menu: a ui-sdk menu item drawn as its link, which takes the item's role and keys.
  # ui-sdk marks the entry under the pointer or keyboard focus with data-highlighted; the current
  # entry is marked with aria-current. With `method:` the link submits through Turbo, as a menu
  # item holds one link or button and a form would come between them.
  # Its look is the registry's `menu_item`, whose `variant:` sets the entry's text colour and its
  # highlight; current is the same for every variant.
  class MenuItemComponent < ViewComponent::Base
    include LooksHelper

    def initialize(href:, method: nil, current: false, variant: :default)
      super()
      @href = href
      @method = method
      @current = current
      @variant = variant
    end

    def call
      tag.ui_menu_item("as-child": true) do
        link_to(content, @href, class: look(:menu_item, variant: @variant),
                                aria: { current: (@current ? "page" : nil) }, data: { turbo_method: @method })
      end
    end
  end
end
