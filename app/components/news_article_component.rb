# frozen_string_literal: true

# NewsArticle: one news article, its thumbnail above its title and content, as readers and the admin
# preview see it. The Article template places it beside the latest news.
class NewsArticleComponent < ViewComponent::Base
  include LooksHelper

  def initialize(news:, **html)
    super()
    @news = news
    @html = html
  end
end
