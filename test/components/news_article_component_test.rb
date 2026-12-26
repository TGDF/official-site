# frozen_string_literal: true

require "test_helper"

class NewsArticleComponentTest < ViewComponent::TestCase
  test "shows the article's thumbnail, date, title and content" do
    news = news(:published)
    with_request_url("/news/#{news.slug}") do
      render_inline(NewsArticleComponent.new(news:, id: "news"))
    end

    assert_selector "article#news img"
    assert_selector "article#news h1", text: "報名開始"
    assert_selector "article#news time[datetime]"
    assert_selector "article#news .prose"
  end
end
