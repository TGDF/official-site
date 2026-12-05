# frozen_string_literal: true

module Ui
  # One entry of a navigation, optionally with its icon, marked aria-current when it leads to the
  # current page. Without `current:` the current request decides from the path. A link entry is
  # quiet until hovered or current; an action entry, such as buying a ticket, stands out as a call
  # to action. Each theme sizes the entry: the site header's roomy text entries, the admin
  # sidebar's dense ones beside their icon.
  class NavItemComponent < ViewComponent::Base
    include NavbarHelper
    include LooksHelper

    def initialize(path:, name: nil, icon: nil, current: nil, target: nil, variant: :link, visible: true)
      super()
      @name = name
      @path = path
      @icon = icon
      @current = current
      @target = target
      @variant = variant
      @visible = visible
    end

    def call
      link_to(@path, class: look(:nav_item, variant: @variant, content: @icon ? :icon : :text), target: @target,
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
