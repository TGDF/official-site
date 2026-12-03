# frozen_string_literal: true

# @display theme front
# The sticky site header: the logo, the page links, the language switch and the calls to action.
#
# - Level: Component
# - Kind: Domain
# - Used in: app/views/layouts/application.html.erb
class NavigationComponentPreview < ViewComponent::Preview
  # A site selling tickets: the page links and a buy ticket button.
  def default
    render_navigation(site)
  end

  # Secondary items from the site's menus, shown as buttons beside the language switch.
  def with_secondary_items
    render(NavigationComponent.new(current_site: site, current_locale: :"zh-TW")) do |navigation|
      navigation.with_primary_items(primary_items)
      navigation.with_secondary_item(name: "志工招募", path: "/volunteers", button: true)
    end
  end

  # A site streaming the event: watch now and pre-register buttons replace the buy ticket button.
  def streaming
    render_navigation(site(streaming_enabled: true, streaming_track_1_url: "#", streaming_track_3_url: "#"))
  end

  # A site whose survey has opened: a survey button follows the calls to action.
  def with_survey
    render_navigation(site(survey_url: "#", survey_enabled_at: 1.day.ago))
  end

  # A site with no ticket link: no call to action, only the language switch.
  def without_ticket_link
    render_navigation(site(ticket_buy_link: nil))
  end

  private

  def site(**options)
    Site.new(name: "TGDF", domain: "preview.localhost", ticket_buy_link: "#", **options)
  end

  def primary_items
    [ { name: "首頁", path: "/" }, { name: "講者", path: "/speakers" }, { name: "議程表", path: "/agenda" } ]
  end

  def render_navigation(current_site)
    render(NavigationComponent.new(current_site:, current_locale: :"zh-TW")) do |navigation|
      navigation.with_primary_items(primary_items)
    end
  end
end
