# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# A news entry in a list: thumbnail, title, an excerpt of the content and a link to read more, stacked
# below large screens and side by side from them.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/news/index.html.erb (h2), app/views/pages/index/_news.html.erb (h3)
class NewsItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An entry in a list, its content cut to an excerpt; its heading level follows the page outline.
  # @param heading_level select [2, 3]
  def default(heading_level: 2)
    render(NewsItemComponent.new(news: listed_news, heading_level: heading_level.to_i))
  end

  private

  def listed_news
    content = "<p>#{'Registration for the forum is open now, with early bird tickets until June. ' * 4}</p>"
    with_image(News.new(title: "報名開始", slug: "registration-open", created_at: Time.current, content:), :thumbnail)
  end
end
