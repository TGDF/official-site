# frozen_string_literal: true

# @display theme front
# A news entry, laid out for where it is listed. In a list: thumbnail, title, an excerpt of the content
# and a link to read more, stacked below large screens and side by side from them. Beside an article:
# a small square thumbnail, the title and its date.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/news/index.html.erb (list, h2), app/views/pages/index/_news.html.erb (list, h3),
#   app/components/news_article_component.html.erb (side)
class NewsItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An entry in a list, its content cut to an excerpt; its heading level follows the page outline.
  # @param heading_level select [2, 3]
  def default(heading_level: 2)
    render(NewsItemComponent.new(news: listed_news, heading_level: heading_level.to_i))
  end

  # Latest entries beside an article, in their real root, the article's aside: a third of the page on
  # large screens and the full width below them. A short title, a title that wraps, and a long
  # unbroken word.
  def side
    latest = [
      [ "報名開始", 1.day.ago ],
      [ "議程公布：三天七十場講座與工作坊，涵蓋遊戲設計、程式、美術與聲音", 3.days.ago ],
      [ "https://2025.tgdf.tw/agenda/sessions/game-audio-workshop", 5.days.ago ]
    ].map { |title, created_at| news(title, created_at) }
    render(NewsArticleComponent.new(news: latest.first, latest:, latest_title: "最新消息"))
  end

  # An entry in a list in the admin theme, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render(NewsItemComponent.new(news: listed_news, heading_level: 2))
  end

  private

  def listed_news
    content = "<p>#{'Registration for the forum is open now, with early bird tickets until June. ' * 4}</p>"
    with_image(News.new(title: "報名開始", slug: "registration-open", created_at: Time.current, content:), :thumbnail)
  end

  def news(title, created_at)
    with_image(News.new(title:, slug: title, content: "<p>Registration is open.</p>", created_at:), :thumbnail)
  end
end
