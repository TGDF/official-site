# frozen_string_literal: true

# @display theme front
# A news article beside the latest news, as readers and the admin preview see it: side by side
# on large screens, the latest news below the article on smaller ones.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/news/show.html.erb, app/views/admin/news/preview.html.erb
class NewsArticleComponentPreview < ViewComponent::Preview
  include PreviewImages

  # An article with its thumbnail and content, and the latest news in the aside.
  # @param latest_title text
  def default(latest_title: "最新消息")
    news = news("報名開始", 1.day.ago)
    latest = [ news, news("議程公布", 3.days.ago), news("夜市攤位招募", 7.days.ago) ]
    render(NewsArticleComponent.new(news:, latest:, latest_title:))
  end

  private

  def news(title, created_at)
    with_image(News.new(title:, slug: title, content: "<p>Registration is open.</p>", created_at:), :thumbnail)
  end
end
