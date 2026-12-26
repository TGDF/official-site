# frozen_string_literal: true

require "test_helper"

class NewsItemComponentTest < ViewComponent::TestCase
  include Components::NewsData

  test "links the news title in a list" do
    render_item(create_news(title: "報名即將開始"))

    assert_link "報名即將開始"
  end

  test "titles a list entry at the heading level it is given" do
    render_item(create_news(title: "報名即將開始"), heading_level: 2)

    assert_selector "h2", text: "報名即將開始"
  end

  test "dates the entry" do
    render_item(create_news(title: "報名即將開始", created_at: Time.zone.parse("2022-08-31")))

    assert_selector "time[datetime]", text: "8/31"
  end

  test "stretches its one link, the title, over the entry and its picture" do
    render_item(create_news(title: "報名即將開始"))

    assert_selector "article.relative a", count: 1
    assert_selector "a[data-stretched]", text: "報名即將開始"
    assert_selector "article img[width='640'][height='360']"
  end

  test "adds an excerpt in plain text to the featured entry only" do
    news = create_news(title: "報名即將開始", content: "<p>歡迎<strong>報名</strong></p>")
    render_item(news, featured: true)

    assert_selector "img[width='1024'][height='576']"
    assert_text "歡迎報名"

    render_item(news)

    assert_no_text "歡迎報名"
  end

  private

  def render_item(news, **options)
    with_request_url("/") { render_inline(NewsItemComponent.new(news:, **options)) }
  end
end
