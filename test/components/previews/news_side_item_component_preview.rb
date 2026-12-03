# frozen_string_literal: true

# @display theme front
# A latest-news entry: a small square thumbnail, the title and its date. Shown in its real
# root, the aside of a news article, which is a third of the page on large screens and the full
# width below them.
#
# - Level: Part of NewsArticle
# - Kind: Domain
# - Used in: app/components/news_article_component.html.erb
class NewsSideItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # Entries with a short title, a title that wraps, and a long unbroken word.
  def default
    latest = [
      [ "報名開始", 1.day.ago ],
      [ "議程公布：三天七十場講座與工作坊，涵蓋遊戲設計、程式、美術與聲音", 3.days.ago ],
      [ "https://2025.tgdf.tw/agenda/sessions/game-audio-workshop", 5.days.ago ]
    ].map { |title, created_at| news(title, created_at) }
    render(NewsArticleComponent.new(news: latest.first, latest:, latest_title: "最新消息"))
  end

  private

  def news(title, created_at)
    with_image(News.new(title:, slug: title, content: "<p>Registration is open.</p>", created_at:), :thumbnail)
  end
end
