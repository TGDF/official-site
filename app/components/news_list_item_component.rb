# frozen_string_literal: true

class NewsListItemComponent < ViewComponent::Base
  with_collection_parameter :news

  def initialize(news:, heading_level:)
    super()
    @news = news
    @heading_level = heading_level
  end
end
