# frozen_string_literal: true

# A news article beside the latest news, as readers and the admin preview see it.
class NewsArticleComponent < ViewComponent::Base
  def initialize(news:, latest:, latest_title:)
    super()
    @news = news
    @latest = latest
    @latest_title = latest_title
  end
end
