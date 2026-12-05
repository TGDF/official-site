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

  test "links to read more in a list" do
    render_item(create_news(title: "報名即將開始"))

    assert_link "了解更多"
  end

  test "draws read more as an inline square button" do
    render_item(create_news(title: "報名即將開始"))

    assert_equal look(:button, size: :inline, shape: :square), classes(page.find_link("了解更多"))
  end

  test "renders the content as HTML in a list" do
    render_item(create_news(title: "報名即將開始", content: "<p>歡迎報名</p>"))

    assert_selector "p", text: "歡迎報名"
    assert_no_text "<p>歡迎報名</p>"
  end

  test "links the news title beside an article" do
    render_item(create_news(title: "報名即將開始"), layout: :side)

    assert_link "報名即將開始"
  end

  test "draws the thumbnail beside an article at the small square's size" do
    render_item(create_news(title: "報名即將開始"), layout: :side)

    assert_selector "img[width='80'][height='80']:not(.w-full)"
  end

  test "dates an entry beside an article" do
    render_item(create_news(title: "報名即將開始", created_at: Time.zone.parse("2022-08-31")), layout: :side)

    assert_selector "time[datetime]", text: "08月31日 00:00"
  end

  test "leaves the excerpt and read more out beside an article" do
    render_item(create_news(title: "報名即將開始"), layout: :side)

    assert_no_link "了解更多"
    assert_no_text "歡迎報名"
  end

  private

  # The classes the registry gives a look, as the component asks for them.
  def look(...) = ApplicationController.helpers.look(...).split.sort

  def classes(element) = element[:class].split.sort

  def render_item(news, **options)
    with_request_url("/") { render_inline(NewsItemComponent.new(news:, **options)) }
  end
end
