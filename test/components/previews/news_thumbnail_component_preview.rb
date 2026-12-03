# frozen_string_literal: true

# @display theme front
# A news thumbnail, with the publish date over it unless shown as a small square.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/components/news_article_component.html.erb, app/components/news_list_item_component.html.erb, app/components/news_side_item_component.html.erb
class NewsThumbnailComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A thumbnail with the publish date over it.
  # @param size select {{ ImageVariants::NEWS_THUMBNAIL.keys }}
  # @display max_width 770px
  def default(size: :medium)
    render(NewsThumbnailComponent.new(news:, size: size.to_sym))
  end

  # The small square thumbnail of the latest news, without the date.
  # @display max_width 80px
  def small_square
    render(NewsThumbnailComponent.new(news:, size: :small_square))
  end

  private

  def news
    with_image(News.new(created_at: Time.current), :thumbnail)
  end
end
