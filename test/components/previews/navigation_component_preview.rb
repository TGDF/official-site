# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# The sticky site header: the logo, the page links, the language switch and the calls to action.
# Below xl the menus collapse behind the toggle, on ui-sdk Collapsible; the calls to action are Buttons.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/layouts/application.html.erb
class NavigationComponentPreview < ViewComponent::Preview
  # The page links an opened site lists (NavigationItem#primary_menu_items).
  PRIMARY_ITEMS = { home: "/", news: "/news", speakers: "/speakers", agenda: "/agenda", sponsors: "/sponsors",
                    indie_spaces: "/indie_spaces", night_market: "/night_market", code_of_conduct: "/code_of_conduct" }.freeze

  # A site selling tickets: every page link and a buy ticket call to action. Below xl the items collapse
  # behind the toggle; open shows them as the toggle does.
  # @param locale select {{ %w[zh-TW en] }}
  # @param open toggle
  def default(locale: "zh-TW", open: false)
    render_navigation(site, locale:, open:)
  end

  # A second call to action beside the ticket one. Streaming, a survey and the site's own menu each add one.
  # @param locale select {{ %w[zh-TW en] }}
  def with_secondary_items(locale: "zh-TW")
    render_navigation(site, locale:, secondary_items: [ { name: "志工招募", path: "/volunteers" } ])
  end

  # A site with no ticket link: no call to action, only the language switch.
  def without_ticket_link
    render_navigation(site(ticket_buy_link: nil))
  end

  private

  def site(**options)
    Site.new(name: "TGDF", domain: "preview.localhost", ticket_buy_link: "#", **options)
  end

  def render_navigation(current_site, locale: "zh-TW", secondary_items: [], open: false)
    render_with_template(template: "navigation_component_preview/navigation",
                         locals: { current_site:, locale: locale.to_sym, primary_items: PRIMARY_ITEMS, secondary_items:, open: })
  end
end
