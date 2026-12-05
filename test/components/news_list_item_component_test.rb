# frozen_string_literal: true

require "test_helper"

class NewsListItemComponentTest < ViewComponent::TestCase
  include Components::NewsData

  test "draws the news item's list layout at the given heading level" do
    news = create_news(title: "報名即將開始")
    with_request_url("/") { render_inline(NewsListItemComponent.new(news:, heading_level: 2)) }

    assert_selector "h2", text: "報名即將開始"
    assert_link "了解更多"
  end
end
