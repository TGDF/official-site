# frozen_string_literal: true

module Ui
    # A link in the site navigation, marked when its path holds the current page; a button
    # item stands out as a call to action.
    class NavItemComponent < ViewComponent::Base
    include NavbarHelper

    BASE_STYLES = %w[hover:text-primary].freeze
    BASE_LINK_STYLES = %w[inline-block px-4 py-2 lg:px-2].freeze

    def initialize(name:, path:, target: nil, button: false, visible: true)
      super()
      @name = name
      @path = path
      @target = target
      @button = button
      @visible = visible
    end

    def render?
      valid? && visible?
    end

    def button?
      @button == true
    end

    def visible?
      @visible == true
    end

    def valid?
      @name.present? && @path.present?
    end

    def style
      if current_path_under?(@path)
        [ "text-primary" ]
      else
        [ "text-muted-foreground" ]
      end.concat(BASE_STYLES).join(" ")
    end

    def link_style
      if button?
        [ "rounded bg-primary text-primary-foreground hover:bg-primary-hover" ]
      else
        []
      end.concat(BASE_LINK_STYLES).join(" ")
    end
    end
end
