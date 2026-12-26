# frozen_string_literal: true

require "test_helper"

class PassComponentTest < ViewComponent::TestCase
  test "shows the regular pass name" do
    render_pass create_site(ticket_personal_price: 1000)

    assert_text "一般票"
  end

  test "shows the regular price" do
    render_pass create_site(ticket_personal_price: 1000)

    assert_text(/NT\$\s*1,000/)
  end

  test "shows the early bird pass name in the early bird period" do
    render_early_bird_pass

    assert_text "早鳥票"
  end

  test "shows the early bird price in the early bird period" do
    render_early_bird_pass

    assert_text(/NT\$\s*800/)
  end

  test "shows the early bird deadline in the early bird period" do
    render_early_bird_pass

    assert_text "早鳥票優惠至 2022年08月31日 截止"
  end

  test "leads to where it is sold, and has no button before there is such a place" do
    render_pass Site.new(ticket_personal_price: 1000, ticket_buy_link: "https://tickets.example")
    assert_link "立即購票", href: "https://tickets.example"

    render_pass Site.new(ticket_personal_price: 1000)
    assert_no_selector "a, button"
  end

  private

  def create_site(**prices)
    Site.create!(name: "Pass Site", domain: "pass.example.localhost", **prices)
  end

  def render_pass(site)
    with_request_url("/") { render_inline(PassComponent.new(plan: :personal, site:)) }
  end

  def render_early_bird_pass
    travel_to(Time.zone.parse("2022-08-25"))
    site = create_site(ticket_personal_price: 1000, ticket_early_personal_price: 800,
                       ticket_early_bird_due_to: Time.zone.parse("2022-08-31"))
    render_pass(site)
  end
end
