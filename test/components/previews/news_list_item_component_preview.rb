# frozen_string_literal: true

# @display theme front
class NewsListItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    render(NewsListItemComponent.new(news: with_image(News.new(title: "報名開始", content: "<p>Registration is open.</p>", created_at: Time.current), :thumbnail)))
  end
end
