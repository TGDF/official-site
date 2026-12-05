# frozen_string_literal: true

require "test_helper"

class NewsSideItemComponentTest < ViewComponent::TestCase
  include Components::NewsData

  test "draws the news item's side layout" do
    news = create_news(title: "報名即將開始", created_at: Time.zone.parse("2022-08-31"))
    with_request_url("/") { render_inline(NewsSideItemComponent.new(news:)) }

    assert_link "報名即將開始"
    assert_selector "time", text: "08月31日 00:00"
  end
end
