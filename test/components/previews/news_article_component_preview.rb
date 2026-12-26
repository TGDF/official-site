# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# One news article: its date and title on a panel over its thumbnail, then its content. The
# Article template places it above the latest news.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/news/show.html.erb, which the admin preview renders too
class NewsArticleComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An article with its thumbnail and content.
  def default
    render(NewsArticleComponent.new(news: with_image(News.new(title: "報名開始", slug: "registration", content: "<p>Registration is open.</p>",
                                                              created_at: 1.day.ago), :thumbnail)))
  end
end
