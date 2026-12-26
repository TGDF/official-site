# frozen_string_literal: true

module Ui
  # One entry of a navigation, optionally with its icon, marked aria-current when it leads to the
  # current page. Without `current:` the current request decides from the path. An entry is quiet
  # until hovered or current; a call to action beside it is a Button. A `sm` one sits under another, set in
  # past its icon. `marker:` draws the current one filled, or on a Ribbon in the front's header, whose
  # row gives it its size.
  class NavItemComponent < ViewComponent::Base
    include NavbarHelper
    include LooksHelper

    def initialize(path:, name: nil, icon: nil, current: nil, target: nil, visible: true, size: :md, marker: :fill)
      super()
      @name = name
      @path = path
      @icon = icon
      @current = current
      @target = target
      @visible = visible
      @size = marker == :ribbon ? :none : size
      @marker = marker
    end

    def call
      link_to(@path, class: look(:nav_item, size: @size, marker: @marker), target: @target,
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
      return render(Ui::RibbonComponent.new(size: :md, tone: :secondary)) { @name } if @marker == :ribbon && current?
      return @name unless @icon

      safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(@name) ])
    end
  end
end
