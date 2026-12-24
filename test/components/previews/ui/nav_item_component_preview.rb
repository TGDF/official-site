# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme front
  # One entry of a navigation, marked aria-current when it leads to the current page and drawn
  # with the selected role; each theme gives that role its own value. Shown in its real roots:
  # the site header (text entries) and the admin sidebar (entries with an icon).
  #
  # - Level: Atom
  # - Kind: Navigation
  # - Used in: app/components/navigation_component.html.erb, app/components/ui/sidebar_group_component.rb,
  #   app/helpers/admin/sidebar_helper.rb
  class NavItemComponentPreview < ViewComponent::Preview
    # An entry by itself: a page link, optionally the current page, or an action such as buying a ticket.
    # @param variant select {{ DesignSystem.registry.values(:nav_item, :variant) }}
    # @param current toggle
    def default(variant: :link, current: false)
      render(Ui::NavItemComponent.new(name: "講者", path: "/speakers", variant: variant.to_sym, current:))
    end

    # The link to the page being shown in the site header, beside one that is not.
    def current
      render_with_template(template: "ui/nav_item_component_preview/navigation",
                           locals: { primary: { "講者" => :current, "議程" => "/agenda" } })
    end

    # Sidebar entries with their icons, the second the current page.
    # @display theme admin
    def sidebar
      render_with_template
    end
  end
end
