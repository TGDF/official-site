# frozen_string_literal: true

# A news entry in a list: its thumbnail, title, an excerpt and a link to read more, stacked below
# large screens and side by side from them.
class NewsItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :news

  def initialize(news:, heading_level: 3)
    super()
    @news = news
    @heading_level = heading_level
  end

  def excerpt
    truncate(sanitize(@news.content&.body&.to_html), length: 150, escape: false)
  end
end
