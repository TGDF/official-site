# frozen_string_literal: true

# @display theme front
# @display max_width 400px
class NewsSideItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    render(NewsSideItemComponent.new(news: with_image(News.new(title: "報名開始", created_at: Time.current), :thumbnail)))
  end
end
