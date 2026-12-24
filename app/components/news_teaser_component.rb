# frozen_string_literal: true

# A news entry offered beside an article: a small square thumbnail, the title and its date.
class NewsTeaserComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :news

  delegate :created_at, to: :@news

  def initialize(news:)
    super()
    @news = news
  end
end
