# frozen_string_literal: true

# @display theme front
class NewsArticleComponentPreview < ViewComponent::Preview
  def default
    news = with_image(News.new(title: "報名開始", content: "<p>Registration is open.</p>", created_at: Time.current), :thumbnail)
    render(NewsArticleComponent.new(news:, latest: [ news ], latest_title: "最新消息"))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
