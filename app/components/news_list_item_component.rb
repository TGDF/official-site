# frozen_string_literal: true

# Alias for callers not yet moved: a news entry in a list is NewsItemComponent's list layout.
class NewsListItemComponent < ViewComponent::Base
  with_collection_parameter :news

  def initialize(news:, heading_level:)
    super()
    @news = news
    @heading_level = heading_level
  end

  def call
    render NewsItemComponent.new(news: @news, layout: :list, heading_level: @heading_level)
  end
end
