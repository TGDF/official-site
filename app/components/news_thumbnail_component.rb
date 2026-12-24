# frozen_string_literal: true

# A news thumbnail filling the frame the caller sizes, with the publish date on its corner.
class NewsThumbnailComponent < ViewComponent::Base
  include LooksHelper

  delegate_missing_to :@news

  def initialize(news:, **html)
    super()
    @news = news
    @html = html
  end

  def frame_attributes
    @html.merge(class: look(:news_thumbnail, class: @html[:class]))
  end
end
