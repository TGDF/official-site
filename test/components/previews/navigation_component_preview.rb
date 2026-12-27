# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# The sticky site header: the logo and the page links, under a row with the language switch and the calls to
# action, which scrolls away with the page.
# Below xl the first call to action stays in the bar and the menus open from the toggle over the whole
# screen, on ui-sdk Collapsible.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/layouts/application.html.erb
class NavigationComponentPreview < ViewComponent::Preview
  # The page links an opened site lists (NavigationItem#primary_menu_items).
  PRIMARY_ITEMS = { home: "/", news: "/news", speakers: "/speakers", agenda: "/agenda", sponsors: "/sponsors",
                    indie_spaces: "/indie_spaces", night_market: "/night_market", code_of_conduct: "/code_of_conduct" }.freeze

  # The calls to action on the right, in order: the ones a site adds to its own menu, any number of
  # them, then the ticket link.
  BUTTONS = %w[志工招募 活動問卷].freeze

  # Every page link, the language switch and as many buttons as chosen. Below xl the items collapse
  # behind the toggle; open shows them as the toggle does.
  # @param buttons select [0, 1, 2, 3]
  # @param locale select {{ %w[zh-TW en] }}
  # @param open toggle
  def default(buttons: 1, locale: "zh-TW", open: false)
    buttons = buttons.to_i
    site = Site.new(name: "TGDF", domain: "preview.localhost", tickets_status: "open", ticket_buy_link: ("#" if buttons.positive?))
    secondary_items = BUTTONS.first([ buttons - 1, 0 ].max).map { { name: it, path: "#" } }

    render_with_template(template: "navigation_component_preview/navigation",
                         locals: { current_site: site, locale: locale.to_sym, primary_items: PRIMARY_ITEMS, secondary_items:, open: })
  end
end
