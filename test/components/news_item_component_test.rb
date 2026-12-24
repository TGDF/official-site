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

    assert_equal look(:button), classes(page.find_link("了解更多"))
  end

  test "renders the content as HTML in a list" do
    render_item(create_news(title: "報名即將開始", content: "<p>歡迎報名</p>"))

    assert_selector "p", text: "歡迎報名"
    assert_no_text "<p>歡迎報名</p>"
  end

  private

  # The classes the registry gives a look, as the component asks for them.
  def look(...) = ApplicationController.helpers.look(...).split.sort

  def classes(element) = element[:class].split.sort

  def render_item(news, **options)
    with_request_url("/") { render_inline(NewsItemComponent.new(news:, **options)) }
  end
end
