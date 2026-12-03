# frozen_string_literal: true

# @display theme front
class NewsArticleComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    news = with_image(News.new(title: "報名開始", content: "<p>Registration is open.</p>", created_at: Time.current), :thumbnail)
    render(NewsArticleComponent.new(news:, latest: [ news ], latest_title: "最新消息"))
  end
end
