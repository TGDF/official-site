# frozen_string_literal: true

# The sticky site header: the logo, the menus and the calls to action. Below xl the menus
# collapse behind the toggle, so the full item set never crowds the row in either language; `open`
# renders them expanded, as the toggle shows them.
class NavigationComponent < ViewComponent::Base
  renders_many :primary_items, "Ui::NavItemComponent"
  renders_many :secondary_items, "Ui::NavItemComponent"

  attr_reader :current_site, :current_locale

  def initialize(current_site:, current_locale:, open: false)
    super()

    @current_site = current_site
    @current_locale = current_locale
    @open = open
  end

  def open?
    @open == true
  end
end
