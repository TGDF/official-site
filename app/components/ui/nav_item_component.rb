# frozen_string_literal: true

module Ui
  # One entry of a navigation, optionally with its icon, marked aria-current when it leads to the
  # current page. Without `current:` the current request decides from the path.
  class NavItemComponent < ViewComponent::Base
    include NavbarHelper

    BASE = "inline-flex items-center gap-2 rounded-control text-label #{States::CURRENT} #{States::FOCUS}".freeze
    # The box: the sidebar's dense entries, or the site header's entries.
    SIZES = {
      sm: "h-8 px-3",
      lg: "h-10 px-4"
    }.freeze
    VARIANTS = {
      link: "text-muted-foreground #{States::HOVER}",
      # Alias for callers not yet moved: a call to action renders a primary Button.
      button: nil
    }.freeze

    def initialize(path:, name: nil, icon: nil, current: nil, target: nil, variant: :link, size: :lg, visible: true, list_item: true)
      super()
      @name = name
      @path = path
      @icon = icon
      @current = current
      @target = target
      @variant = variant
      @size = size
      @visible = visible
      @list_item = list_item
    end

    def call
      # Alias for callers not yet moved: the site header's lists take each entry as an <li>.
      return tag.li { entry } if @list_item

      entry
    end

    def render?
      valid? && visible?
    end

    def visible?
      @visible == true
    end

    def valid?
      @name.present? && @path.present?
    end

    def current?
      @current.nil? ? current_path_under?(@path) : @current
    end

    private

    def entry
      look = VARIANTS.fetch(@variant)
      return render(Ui::ButtonComponent.new(href: @path, target: @target)) { @name } if @variant == :button

      link_to(@path, class: class_names(BASE, look, SIZES.fetch(@size)), target: @target, aria: { current: current? ? "page" : nil }) { label }
    end

    def label
      return @name unless @icon

      safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(@name) ])
    end
  end
end
