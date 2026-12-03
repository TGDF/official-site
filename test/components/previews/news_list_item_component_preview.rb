# frozen_string_literal: true

# @display theme front
# A news entry in a list: thumbnail, title, an excerpt of the content and a link to read more.
# Stacked below large screens, side by side from them.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/news/index.html.erb (h2), app/views/pages/index/_news.html.erb (h3)
class NewsListItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An entry whose content is cut to an excerpt; its heading level follows the page outline.
  # @param heading_level select [2, 3]
  def default(heading_level: 2)
    news = News.new(title: "報名開始", slug: "registration-open", created_at: Time.current,
                    content: "<p>#{'Registration for the forum is open now, with early bird tickets until June. ' * 4}</p>")
    render(NewsListItemComponent.new(news: with_image(news, :thumbnail), heading_level: heading_level.to_i))
  end
end
