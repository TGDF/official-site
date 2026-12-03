# frozen_string_literal: true

# A news thumbnail drawn at its variant's size, with the publish date over it unless shown as a
# small square. The frame fits the image, so the date sits on the image's corner.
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
    @html.merge(class: class_names("relative w-fit max-w-full", @html[:class]))
  end
end
