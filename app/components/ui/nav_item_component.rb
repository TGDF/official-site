# frozen_string_literal: true

module Ui
  # A link in the site navigation, marked aria-current when its path holds the current page;
  # a button item stands out as a call to action.
  class NavItemComponent < ViewComponent::Base
    include NavbarHelper

    # Side padding narrows where NavigationComponent lays the items out in a row.
    BASE = "inline-block rounded px-4 py-2 xl:px-2 #{States::FOCUS}".freeze
    # The front draws the current page in the primary colour, as it did before the design system.
    VARIANTS = {
      link: "text-muted-foreground hover:text-primary aria-current:text-primary",
      button: "bg-primary text-primary-foreground hover:bg-primary-hover"
    }.freeze

    def initialize(name:, path:, target: nil, button: false, visible: true)
      super()
      @name = name
      @path = path
      @target = target
      @button = button
      @visible = visible
    end

    def call
      tag.li do
        link_to @name, @path, class: class_names(BASE, VARIANTS.fetch(variant)), target: @target,
                              aria: { current: current? ? "page" : nil }
      end
    end

    def render?
      valid? && visible?
    end

    def variant
      @button == true ? :button : :link
    end

    def visible?
      @visible == true
    end

    def valid?
      @name.present? && @path.present?
    end

    def current?
      current_path_under?(@path)
    end
  end
end
