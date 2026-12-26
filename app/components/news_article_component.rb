# frozen_string_literal: true

# NewsArticle: one news article, its title and date on a panel over its picture, then its content, as readers
# and the admin preview see it. The Article template places it above the latest news.
class NewsArticleComponent < ViewComponent::Base
  include LooksHelper

  def initialize(news:, **html)
    super()
    @news = news
    @html = html
  end
end
