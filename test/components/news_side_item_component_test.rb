# frozen_string_literal: true

require "test_helper"

class NewsSideItemComponentTest < ViewComponent::TestCase
  include Components::NewsData

  setup do
    news = create_news(title: "報名即將開始", created_at: Time.zone.parse("2022-08-31"))
    with_request_url("/") { render_inline(NewsSideItemComponent.new(news:)) }
  end

  test "links the news title" do
    assert_link "報名即將開始"
  end

  test "draws the thumbnail at the small square's size" do
    assert_selector "img[width='80'][height='80']"
  end

  test "shows the creation time" do
    assert_selector "time", text: "08月31日 00:00"
  end
end
