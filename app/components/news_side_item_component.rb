# frozen_string_literal: true

# Alias for callers not yet moved: a news entry beside an article is NewsItemComponent's side layout.
class NewsSideItemComponent < ViewComponent::Base
  with_collection_parameter :news

  def initialize(news:)
    super()
    @news = news
  end

  def call
    render NewsItemComponent.new(news: @news, layout: :side)
  end
end
