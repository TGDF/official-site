# frozen_string_literal: true

require "test_helper"

class NewsTeaserComponentTest < ViewComponent::TestCase
  include Components::NewsData

  test "links the news title" do
    render_teaser

    assert_link "報名即將開始"
  end

  test "draws the thumbnail at the small square's size, without the date on it" do
    render_teaser

    assert_selector "img[width='80'][height='80']:not(.w-full)"
    assert_selector "time", count: 1
  end

  test "dates the entry" do
    render_teaser

    assert_selector "time[datetime]", text: "08月31日 00:00"
  end

  test "leaves the excerpt and read more to the list" do
    render_teaser

    assert_no_link "了解更多"
    assert_no_text "歡迎報名"
  end

  private

  def render_teaser
    news = create_news(title: "報名即將開始", content: "<p>歡迎報名</p>", created_at: Time.zone.parse("2022-08-31"))
    with_request_url("/") { render_inline(NewsTeaserComponent.new(news:)) }
  end
end
