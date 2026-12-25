# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# @display max_width 640px
# A news thumbnail filling the frame the caller sizes, with the publish date on its corner.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/news_article_component.html.erb, app/components/news_item_component.html.erb
class NewsThumbnailComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A thumbnail as an article or a list entry shows it.
  def default
    render(NewsThumbnailComponent.new(news: with_image(News.new(created_at: Time.current), :thumbnail)))
  end
end
