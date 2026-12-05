# frozen_string_literal: true

# @display theme front
# @display max_width 770px
# A news thumbnail filling the frame the caller sizes, with the publish date on its corner. A small square is
# drawn at its variant's size and carries no date.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/news_article_component.html.erb (medium), app/components/news_item_component.html.erb (medium in a list, small_square beside an article)
class NewsThumbnailComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A thumbnail at the size an article or a list entry shows, which carries the date;
  # the small square of the latest news has none.
  # @param size select [medium, small_square]
  def default(size: :medium)
    render(NewsThumbnailComponent.new(news: with_image(News.new(created_at: Time.current), :thumbnail), size: size.to_sym))
  end

  # A thumbnail in the admin theme, where the date's colour differs.
  # @display theme admin
  def admin
    render(NewsThumbnailComponent.new(news: with_image(News.new(created_at: Time.current), :thumbnail)))
  end
end
