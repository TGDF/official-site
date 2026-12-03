# frozen_string_literal: true

require "test_helper"

class NavigationComponentTest < ViewComponent::TestCase
  test "lists the primary menu items" do
    render_navigation

    assert_link "講者", href: "/speakers"
  end

  test "names the menu toggle and points it at the menu" do
    render_navigation

    assert_selector "button[aria-label='選單'][aria-expanded=false][aria-controls=main-menu-items]"
    assert_selector "#main-menu-items.hidden"
  end

  test "shows the menu expanded when open" do
    render_navigation(open: true)

    assert_selector "button[aria-expanded=true]"
    assert_selector "#main-menu-items:not(.hidden)"
  end

  test "names the logo link after the site" do
    render_navigation

    assert_link href: "/", count: 1
    assert_selector "a[href='/'] img[alt='TGDF']"
  end

  test "offers the ticket link while streaming is off" do
    render_navigation(ticket_buy_link: "https://tickets.example")

    assert_link "立即購票", href: "https://tickets.example"
  end

  private

  def render_navigation(open: false, **options)
    site = Site.new(name: "TGDF", domain: "nav.example.localhost", **options)
    with_request_url("/") do
      render_inline(NavigationComponent.new(current_site: site, current_locale: nil, open:)) do |navigation|
        navigation.with_primary_item(name: "講者", path: "/speakers")
      end
    end
  end
end
