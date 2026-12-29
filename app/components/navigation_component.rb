# frozen_string_literal: true

# Navigation: the sticky site header on the year's dark colour, with the logo and the page links, under a
# row of tools: the colour scheme, the language switch and the calls to action. The tools scroll away with the page and come back
# while the keyboard is in the header. Below xl the first call to action stays in the bar and the menus open from
# the toggle over the whole screen, on ui-sdk Collapsible, before the key visual. The tools stand under them, the
# calls to action one below another, as the visual's slant leaves less width the lower they are; from
# xl the menu-breakpoint glue keeps the page links open as one row. `secondary_items:` are the calls to action of the
# site's own secondary menu; a hidden or incomplete one is left out. `open` renders them expanded, as the toggle shows them.
class NavigationComponent < ViewComponent::Base
  include LooksHelper

  # The breakpoint from which the menus show as a row, matching the `xl:` classes.
  ROW_MEDIA = "(min-width: 80rem)"

  renders_many :primary_items, ->(**item) { Ui::NavItemComponent.new(**item, marker: :ribbon) }

  attr_reader :current_site, :current_locale

  def initialize(current_site:, current_locale:, secondary_items: [], slide: nil, open: false)
    super()

    @current_site = current_site
    @current_locale = current_locale
    @secondary_items = secondary_items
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

  # Every call to action as a Button: the site's own, then the links out of it.
  def buttons(size:)
    own = @secondary_items.select { |item| item.fetch(:visible, true) && item[:name].present? && item[:path].present? }
    own.map { |item| Ui::ButtonComponent.new(size:, href: item[:path]).with_content(item[:name]) } +
      calls_to_action.map { |key, url| Ui::ButtonComponent.new(size:, href: url, target: "_blank").with_content(t(".#{key}")) }
  end

  # The links out of the site in its header: while tickets are open, watching
  # or pre-registering while it streams and buying a ticket otherwise; the survey once it opens.
  def calls_to_action
    links = current_site.open?(:tickets) ? ticket_links : {}
    links[:survey] = current_site.survey_url if survey_open?
    links.compact_blank
  end

  def ticket_links
    current_site.streaming_enabled? ? streaming_links : { buy_ticket: current_site.ticket_sale_url }
  end

  def streaming_links
    { watch_now: current_site.streaming_track_1_url, pre_register: current_site.streaming_track_3_url }
  end

  def survey_open?
    current_site.survey_enabled_at.present? && current_site.survey_enabled_at <= Time.zone.now.beginning_of_day
  end
end
