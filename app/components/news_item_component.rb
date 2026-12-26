# frozen_string_literal: true

# A news entry in a list: its picture, and its date and title on a panel over the picture's corner. The
# featured one, first in its list, is larger and adds an excerpt. The title's link covers
# the entry, so all of it opens the news.
class NewsItemComponent < ViewComponent::Base
  include LooksHelper

  delegate :created_at, to: :@news

  def initialize(news:, heading_level: 3, featured: false)
    super()
    @news = news
    @heading_level = heading_level
    @featured = featured
    @axes = { featured: }
  end

  def excerpt
    truncate(@news.content&.to_plain_text, length: 150)
  end
end
