# frozen_string_literal: true

# The sticky site header: the logo, the menus and the calls to action.
class NavigationComponent < ViewComponent::Base
  renders_many :primary_items, "Ui::NavItemComponent"
  renders_many :secondary_items, "Ui::NavItemComponent"

  attr_reader :current_site, :current_locale

  def initialize(current_site:, current_locale:)
    super()

    @current_site = current_site
    @current_locale = current_locale
  end
end
