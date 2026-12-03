# frozen_string_literal: true

# A news thumbnail filling the frame the caller sizes, with the publish date on its corner unless
# shown as a small square.
class NewsThumbnailComponent < ViewComponent::Base
  delegate_missing_to :@news

  def initialize(news:, size: :medium, **html)
    super()
    @news = news
    @size = size
    @html = html
  end

  def calendar_visible?
    @size != :small_square
  end

  def frame_attributes
    @html.merge(class: class_names("relative", @html[:class]))
  end
end
