# frozen_string_literal: true

module Ui
  # Alias for callers not yet moved: a sidebar link is a small NavItem with its icon.
  # Without a link it is a line of information, such as the running version.
  class SidebarItemComponent < ViewComponent::Base
    def initialize(icon:, href: nil, current: false)
      super()
      @href = href
      @icon = icon
      @current = current
    end

    def current?
      @current
    end

    def call
      return information unless @href

      render Ui::NavItemComponent.new(name: content, path: @href, icon: @icon, current: @current, size: :sm, list_item: false)
    end

    private

    def information
      render Ui::TextComponent.new(tag: :div, size: :sm, class: "flex h-8 items-center gap-2 px-3") do
        safe_join([ render(Ui::IconComponent.new(name: @icon)), tag.span(content) ])
      end
    end
  end
end
