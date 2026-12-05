# frozen_string_literal: true

# Navigation: the sticky site header, with the logo, the page links, the language switch and the
# calls to action. Below xl the menus collapse behind the toggle on ui-sdk Collapsible, so the full
# item set never crowds the row in either language; from xl the menu-breakpoint glue keeps them open
# as one row. `open` renders them expanded, as the toggle shows them.
class NavigationComponent < ViewComponent::Base
  # The breakpoint from which the menus show as a row, matching the `xl:` classes.
  ROW_MEDIA = "(min-width: 80rem)"

  renders_many :primary_items, "Ui::NavItemComponent"
  # A call to action from the site's secondary menu, as a primary Button; a hidden or incomplete
  # item renders nothing. Every one is a Button, so `variant:` is ignored.
  # Alias for callers not yet moved: NavigationItem#secondary_menu_items still passes `variant: :button`.
  renders_many :secondary_items, lambda { |name:, path:, visible: true, target: nil, **|
    next "" unless visible && name.present? && path.present?

    Ui::ButtonComponent.new(href: path, target:).with_content(name)
  }

  attr_reader :current_site, :current_locale

  # The other language a page offers, as LanguageSwitchButtonComponent names it too.
  def self.other_locale(current_locale)
    (current_locale || :"zh-TW") == :"zh-TW" ? :en : :"zh-TW"
  end

  def initialize(current_site:, current_locale:, open: false)
    super()

    @current_site = current_site
    @current_locale = current_locale
    @open = open
  end

  def open?
    @open == true
  end

  private

  def other_locale
    self.class.other_locale(current_locale)
  end

  # The links out of the site in its header, each a primary Button: watching or pre-registering
  # while it streams, buying a ticket otherwise, and the survey once it opens.
  def calls_to_action
    links = current_site.streaming_enabled? ? streaming_links : { buy_ticket: current_site.ticket_buy_link }
    links[:survey] = current_site.survey_url if survey_open?
    links.compact_blank
  end

  def streaming_links
    { watch_now: current_site.streaming_track_1_url, pre_register: current_site.streaming_track_3_url }
  end

  def survey_open?
    current_site.survey_enabled_at.present? && current_site.survey_enabled_at <= Time.zone.now.beginning_of_day
  end
end
