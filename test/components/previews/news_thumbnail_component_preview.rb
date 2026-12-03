# frozen_string_literal: true

# @display theme front
class NewsThumbnailComponentPreview < ViewComponent::Preview
  # @param size select { choices: [medium, large, small_square] }
  def default(size: :medium)
    render(NewsThumbnailComponent.new(news: with_image(News.new(created_at: Time.current), :thumbnail), size: size.to_sym))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
