# frozen_string_literal: true

# A news entry, laid out for where it is listed (`layout:`). In a list it shows its thumbnail, title,
# an excerpt and a link to read more, stacked below large screens and side by side from them. Beside
# an article it shows a small square thumbnail, the title and its date.
class NewsItemComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :news

  delegate :created_at, to: :@news

  def initialize(news:, layout: :list, heading_level: 3)
    super()
    @news = news
    @layout = layout
    @heading_level = heading_level
  end

  def list?
    @layout == :list
  end

  def excerpt
    truncate(sanitize(@news.content&.body&.to_html), length: 150, escape: false)
  end
end
