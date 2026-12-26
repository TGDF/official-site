# frozen_string_literal: true

# Navigation: the sticky site header on the year's dark colour, with the logo, the page links, the language switch and the
# calls to action. Below xl the first call to action stays in the bar and the menus open from
# the toggle over the whole screen, on ui-sdk Collapsible, ending in the key visual; from xl the menu-breakpoint glue keeps them open
# as one row. `open` renders them expanded, as the toggle shows them.
class NavigationComponent < ViewComponent::Base
  include LooksHelper

  # The breakpoint from which the menus show as a row, matching the `xl:` classes.
  ROW_MEDIA = "(min-width: 80rem)"

  renders_many :primary_items, ->(**item) { Ui::NavItemComponent.new(**item, marker: :ribbon) }
  # A call to action from the site's secondary menu, as a Button; a hidden or incomplete item renders
  # nothing.
  renders_many :secondary_items, lambda { |name:, path:, visible: true, target: nil|
    next "" unless visible == true && name.present? && path.present?

    Ui::ButtonComponent.new(href: path, target:).with_content(name)
  }

  attr_reader :current_site, :current_locale

  def initialize(current_site:, current_locale:, slide: nil, open: false)
    super()

    @current_site = current_site
    @current_locale = current_locale
    @slide = slide
    @open = open
  end

  def open?
    @open == true
  end

  private

  # The other language a page offers.
  def other_locale
    (current_locale || :"zh-TW") == :"zh-TW" ? :en : :"zh-TW"
  end

  # The links out of the site in its header, each a Button: while tickets are open, watching
  # or pre-registering while it streams and buying a ticket otherwise; the survey once it opens.
  def calls_to_action
    links = current_site.open?(:tickets) ? ticket_links : {}
    links[:survey] = current_site.survey_url if survey_open?
    links.compact_blank
  end

  def ticket_links
    current_site.streaming_enabled? ? streaming_links : { buy_ticket: current_site.ticket_buy_link }
  end

  def streaming_links
    { watch_now: current_site.streaming_track_1_url, pre_register: current_site.streaming_track_3_url }
  end

  def survey_open?
    current_site.survey_enabled_at.present? && current_site.survey_enabled_at <= Time.zone.now.beginning_of_day
  end
end
