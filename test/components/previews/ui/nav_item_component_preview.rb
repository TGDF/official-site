# frozen_string_literal: true

module Ui
  # @display theme front
  # A link in the site navigation, marked aria-current when its path holds the current page;
  # a button item stands out as a call to action. Shown in its real root, the site navigation:
  # links in the page menu, buttons in the secondary menu.
  #
  # - Level: Part of Navigation
  # - Kind: Actions
  # - Used in: app/components/navigation_component.html.erb, app/components/language_switch_button_component.html.erb
  class NavItemComponentPreview < ViewComponent::Preview
    # A page link that is not the current page, or a call to action such as a site menu item.
    # @param variant select {{ Ui::NavItemComponent::VARIANTS.keys }}
    def default(variant: :link)
      button = variant.to_sym == :button
      render_in_navigation(primary: button ? {} : { "講者" => "/speakers" },
                           secondary: button ? [ { name: "志工招募", path: "/volunteers" } ] : [])
    end

    # The link to the page being shown, marked aria-current and drawn in the primary colour.
    def current
      render_in_navigation(primary: { "講者" => :current })
    end

    private

    def render_in_navigation(primary:, secondary: [])
      render_with_template(template: "ui/nav_item_component_preview/navigation", locals: { primary:, secondary: })
    end
  end
end
