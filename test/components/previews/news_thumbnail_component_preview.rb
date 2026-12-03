# frozen_string_literal: true

# @display theme front
class NewsThumbnailComponentPreview < ViewComponent::Preview
  include PreviewImages

  # @param size select { choices: [medium, large, small_square] }
  def default(size: :medium)
    render(NewsThumbnailComponent.new(news: with_image(News.new(created_at: Time.current), :thumbnail), size: size.to_sym))
  end
end
