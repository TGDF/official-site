# frozen_string_literal: true

module Ui
  # @display theme front
  # A link in the site navigation, marked when its path holds the current page; a button item stands out as a call to action.
  #
  # - Level: Part of Navigation
  # - Kind: Actions
  # - Used in: app/components/navigation_component.html.erb, app/components/language_switch_button_component.html.erb
  class NavItemComponentPreview < ViewComponent::Preview
    # A page link that is not the current page.
    # @param name text
    # @param button toggle
    def default(name: "講者", button: false)
      render_in_navigation(name:, button:)
    end

    # A call to action, such as buy ticket.
    def button
      render_in_navigation(name: "購票", button: true)
    end

    # The link to the page being shown, marked in the primary colour.
    def current
      render_in_navigation(name: "講者", current: true)
    end

    private

    def render_in_navigation(name:, button: false, current: false)
      render_with_template(template: "ui/nav_item_component_preview/navigation", locals: { name:, button:, current: })
    end
  end
end
