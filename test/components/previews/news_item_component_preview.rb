# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# A news entry in a list: its thumbnail, with its date and title on a panel over the corner.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/news/_list.html.erb, app/views/news/show.html.erb
class NewsItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An entry in a list; the featured one, first in its list, is larger and adds an excerpt.
  # @param featured toggle
  def default(featured: false)
    render(NewsItemComponent.new(news: listed_news, heading_level: 2, featured:))
  end

  private

  def listed_news
    content = "<p>#{'Registration for the forum is open now, with early bird tickets until June. ' * 4}</p>"
    with_image(News.new(title: "報名開始", slug: "registration-open", created_at: Time.current, content:), :thumbnail)
  end
end
