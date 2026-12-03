# frozen_string_literal: true

# @display theme front
# A news thumbnail drawn at its variant's size, with the publish date over it unless shown as a
# small square.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/components/news_article_component.html.erb (medium), app/components/news_list_item_component.html.erb (medium), app/components/news_side_item_component.html.erb (small_square)
class NewsThumbnailComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A thumbnail at the size an article or a list entry shows, which carries the date;
  # the small square of the latest news has none.
  # @param size select [medium, small_square]
  def default(size: :medium)
    render(NewsThumbnailComponent.new(news: with_image(News.new(created_at: Time.current), :thumbnail), size: size.to_sym))
  end
end
