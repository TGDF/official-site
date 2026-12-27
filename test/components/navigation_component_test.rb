# frozen_string_literal: true

require "test_helper"

class NavigationComponentTest < ViewComponent::TestCase
  test "lists the primary menu items" do
    render_navigation

    assert_link "講者", href: "/speakers"
  end

  test "collapses the menus behind a named toggle that points at them" do
    render_navigation

    assert_selector "ui-collapsible:not([default-open]):not([data-open]) ui-collapsible-trigger " \
                    "button[aria-label='選單'][aria-expanded=false][aria-controls=main-menu-items]"
    assert_selector "ui-collapsible ui-collapsible-panel#main-menu-items"
  end

  test "shows the menus expanded when open" do
    render_navigation(open: true)

    assert_selector "ui-collapsible[default-open][data-open] button[aria-expanded=true]"
  end

  test "keeps the menus open as a row from xl" do
    render_navigation

    assert_selector "ui-collapsible[data-controller=menu-breakpoint][data-menu-breakpoint-media-value='(min-width: 80rem)']"
  end

  test "marks the page it is on with a ribbon" do
    with_request_url("/speakers") do
      render_inline(NavigationComponent.new(current_site: Site.new(name: "TGDF"), current_locale: nil)) do |navigation|
        navigation.with_primary_item(name: "講者", path: "/speakers")
        navigation.with_primary_item(name: "新聞", path: "/news")
      end
    end

    assert_equal look(:ribbon, size: :md, tone: :secondary), classes(page.find("a[href='/speakers'][aria-current=page] span"))
    assert_no_selector "a[href='/news'] span"
  end

  test "keeps the first call to action beside the toggle below xl" do
    render_navigation(ticket_buy_link: "https://tickets.example")

    assert_selector "ui-collapsible > a.xl\\:hidden[href='https://tickets.example']", text: "立即購票"
  end

  test "names the logo link after the site" do
    render_navigation

    assert_link href: "/", count: 1
    assert_selector "a[href='/'] img[alt='TGDF']"
  end

  test "offers the ticket link as a button while streaming is off" do
    render_navigation(ticket_buy_link: "https://tickets.example")

    assert_equal look(:button, size: :sm), classes(tools.find("a[href='https://tickets.example'][target=_blank]", text: "立即購票"))
    assert_equal look(:button), classes(menu.find("a[href='https://tickets.example'][target=_blank]", text: "立即購票"))
  end

  test "offers the streams instead of tickets while streaming" do
    render_navigation(ticket_buy_link: "https://tickets.example", streaming_enabled: true,
                      streaming_track_1_url: "https://watch.example", streaming_track_3_url: "https://register.example")

    assert_link "前往參與", href: "https://watch.example"
    assert_link "事前登錄", href: "https://register.example"
    assert_no_link "立即購票"
  end

  test "offers no tickets while the year only calls for proposals" do
    render_navigation(**only_proposals, ticket_buy_link: "https://tickets.example")

    assert_no_link "立即購票"
  end

  test "offers no streams but still the survey while the year only calls for proposals" do
    render_navigation(**only_proposals, streaming_enabled: true, streaming_track_1_url: "https://watch.example",
                      survey_url: "https://survey.example", survey_enabled_at: 1.day.ago)

    assert_no_link "前往參與"
    assert_link "會後問卷", href: "https://survey.example"
  end

  test "offers the survey once it opens" do
    render_navigation(survey_url: "https://survey.example", survey_enabled_at: 1.day.ago)

    assert_link "會後問卷", href: "https://survey.example"
  end

  test "switches to the other language" do
    render_navigation

    [ tools, menu ].each { |place| assert_equal "/en", place.find("a", text: "English")[:href] }
  end

  test "switches to Traditional Chinese from English" do
    render_navigation(locale: :en)

    assert_link "繁體中文", href: "/zh-TW"
  end

  test "draws the visible secondary items as buttons" do
    render_navigation(secondary_items: [ { name: "志工招募", path: "/volunteers", visible: true }, { name: "隱藏", path: "/hidden", visible: false } ])

    assert_equal look(:button, size: :sm), classes(tools.find("a[href='/volunteers']", text: "志工招募"))
    assert_equal look(:button), classes(menu.find("a[href='/volunteers']", text: "志工招募"))
    assert_no_link "隱藏"
  end

  private

  # The classes the registry gives a look, as the component asks for them.
  def look(...) = ApplicationController.helpers.look(...).split.sort

  # The row above the page links from xl, and the menu that holds the same below it.
  def tools = page.find("[data-testid=header-tools]")
  def menu = page.find_by_id("main-menu-items")

  def classes(element) = element[:class].split.sort

  def render_navigation(open: false, locale: nil, secondary_items: [], **options)
    site = Site.new(name: "TGDF", domain: "nav.example.localhost", tickets_status: "open", **options)
    with_request_url("/") do
      render_inline(NavigationComponent.new(current_site: site, current_locale: locale, secondary_items:, open:)) do |navigation|
        navigation.with_primary_item(name: "講者", path: "/speakers")
      end
    end
  end
end
