# frozen_string_literal: true

module Ui
  # One entry of a navigation, optionally with its icon, marked aria-current when it leads to the
  # current page. Without `current:` the current request decides from the path.
  class NavItemComponent < ViewComponent::Base
    include NavbarHelper

    BASE = "inline-flex items-center gap-2 rounded-control text-label text-muted-foreground " \
           "#{States::HOVER} #{States::CURRENT} #{States::FOCUS}".freeze
    # The box: the sidebar's dense entries, or the site header's entries.
    SIZES = {
      sm: "h-8 px-3",
      lg: "h-10 px-4"
    }.freeze

    def initialize(path:, name: nil, icon: nil, current: nil, target: nil, size: :lg, visible: true)
      super()
      @name = name
      @path = path
      @icon = icon
      @current = current
      @target = target
      @size = size
      @visible = visible
    end

    def call
      link_to(@path, class: class_names(BASE, SIZES.fetch(@size)), target: @target,
                     aria: { current: current? ? "page" : nil }) { label }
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

    def label
      return @name unless @icon

      safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(@name) ])
    end
  end
end
