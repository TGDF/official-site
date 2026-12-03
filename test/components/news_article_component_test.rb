# frozen_string_literal: true

require "test_helper"

class NewsArticleComponentTest < ViewComponent::TestCase
  test "shows the article beside the latest news under the given title" do
    news = news(:published)
    with_request_url("/news/#{news.slug}") do
      render_inline(NewsArticleComponent.new(news:, latest: [ news ], latest_title: "最新消息"))
    end

    assert_selector "article h1.text-primary", text: "報名開始"
    assert_selector "aside h2", text: "最新消息"
    assert_selector "aside a", text: "報名開始"
  end

  test "leaves the latest news list out when there is none" do
    news = news(:published)
    with_request_url("/news/#{news.slug}") do
      render_inline(NewsArticleComponent.new(news:, latest: [], latest_title: "最新消息"))
    end

    assert_selector "aside h2", text: "最新消息"
    assert_no_selector "aside div"
  end
end
