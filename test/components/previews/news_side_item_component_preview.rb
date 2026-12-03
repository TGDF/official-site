# frozen_string_literal: true

# @display theme front
# @display max_width 400px
# A latest-news entry beside an article: a small square thumbnail, the title and its date.
#
# - Level: Part of NewsArticle
# - Kind: Domain
# - Used in: app/components/news_article_component.html.erb
class NewsSideItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # Entries listed in the article's aside.
  def default
    news = [ [ "報名開始", 1.day.ago ], [ "議程公布：三天七十場講座與工作坊", 3.days.ago ] ].map do |title, created_at|
      with_image(News.new(title:, slug: title, created_at:), :thumbnail)
    end
    render_with_template(locals: { news: })
  end
end
