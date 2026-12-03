# frozen_string_literal: true

require "test_helper"

class NewsListItemComponentTest < ViewComponent::TestCase
  include Components::NewsData

  setup do
    news = create_news(title: "報名即將開始", content: "<p>歡迎報名</p>")
    with_request_url("/") { render_inline(NewsListItemComponent.new(news:, heading_level: 2)) }
  end

  test "links the news title" do
    assert_link "報名即將開始"
  end

  test "links to read more" do
    assert_link "了解更多"
  end

  test "renders the content as HTML" do
    assert_selector "p", text: "歡迎報名"
  end

  test "does not show the content markup as text" do
    assert_no_text "<p>歡迎報名</p>"
  end
end
