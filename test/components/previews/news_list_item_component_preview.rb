# frozen_string_literal: true

# @display theme front
# A news entry in a list: thumbnail, title, an excerpt of the content and a link to read more.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/news/index.html.erb, app/views/pages/index/_news.html.erb
class NewsListItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An entry whose content is cut to an excerpt.
  def default
    news = News.new(title: "報名開始", slug: "registration-open", created_at: Time.current,
                    content: "<p>#{'Registration for the forum is open now, with early bird tickets until June. ' * 4}</p>")
    render(NewsListItemComponent.new(news: with_image(news, :thumbnail), heading_level: 2))
  end
end
