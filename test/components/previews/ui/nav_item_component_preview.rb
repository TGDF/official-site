# frozen_string_literal: true

module Ui
  # @display theme front
  # One entry of a navigation, marked aria-current when it leads to the current page and drawn
  # with the selected role; each theme gives that role its own value. Shown in its real roots:
  # the site header (`lg`) and the admin sidebar (`sm`, with an icon).
  #
  # - Level: Atom
  # - Kind: Navigation
  # - Used in: app/components/navigation_component.html.erb, app/components/language_switch_button_component.html.erb,
  #   app/components/ui/sidebar_item_component.rb
  class NavItemComponentPreview < ViewComponent::Preview
    # A page link in the site header, optionally the current page; `button` is the alias still
    # used for calls to action, which renders a primary Button.
    # @param variant select {{ Ui::NavItemComponent::VARIANTS.keys }}
    # @param current toggle
    def default(variant: :link, current: false)
      button = variant.to_sym == :button
      render_with_template(template: "ui/nav_item_component_preview/navigation",
                           locals: { primary: button ? {} : { "講者" => current ? :current : "/speakers" },
                                     secondary: button ? [ { name: "志工招募", path: "/volunteers", variant: :button } ] : [] })
    end

    # The link to the page being shown in the site header, beside one that is not.
    def current
      render_with_template(template: "ui/nav_item_component_preview/navigation",
                           locals: { primary: { "講者" => :current, "議程" => "/agenda" }, secondary: [] })
    end

    # Sidebar entries with their icons, the second the current page.
    # @display theme admin
    # @param size select {{ Ui::NavItemComponent::SIZES.keys }}
    def sidebar(size: :sm)
      render_with_template(locals: { size: size.to_sym })
    end
  end
end
