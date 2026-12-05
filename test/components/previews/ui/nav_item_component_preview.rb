# frozen_string_literal: true

module Ui
  # @display theme front
  # One entry of a navigation, marked aria-current when it leads to the current page and drawn
  # with the selected role; each theme gives that role its own value. Shown in its real roots:
  # the site header (`lg`) and the admin sidebar (`sm`, with an icon).
  #
  # - Level: Atom
  # - Kind: Navigation
  # - Used in: app/components/navigation_component.html.erb, app/components/ui/sidebar_group_component.rb,
  #   app/helpers/admin/sidebar_helper.rb
  class NavItemComponentPreview < ViewComponent::Preview
    # A page link in the site header, optionally the current page.
    # @param current toggle
    def default(current: false)
      render_with_template(template: "ui/nav_item_component_preview/navigation",
                           locals: { primary: { "講者" => current ? :current : "/speakers" } })
    end

    # The link to the page being shown in the site header, beside one that is not.
    def current
      render_with_template(template: "ui/nav_item_component_preview/navigation",
                           locals: { primary: { "講者" => :current, "議程" => "/agenda" } })
    end

    # Sidebar entries with their icons, the second the current page.
    # @display theme admin
    # @param size select {{ Ui::NavItemComponent::SIZES.keys }}
    def sidebar(size: :sm)
      render_with_template(locals: { size: size.to_sym })
    end
  end
end
