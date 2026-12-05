# frozen_string_literal: true

# NewsArticle: a news article beside the latest news, as readers and the admin preview see it.
# The caller places it, such as with a margin in `class:`.
class NewsArticleComponent < ViewComponent::Base
  def initialize(news:, latest:, latest_title:, **html)
    super()
    @news = news
    @latest = latest
    @latest_title = latest_title
    @html = html
  end
end
