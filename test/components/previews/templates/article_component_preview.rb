# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme front
  # A page reading one article over the foot of its Hero, above its related entries.
  #
  # - Level: Template
  # - Used in: app/views/news/show.html.erb, which the admin preview renders too
  class ArticleComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A news article above the latest news.
    def default
      news = news("報名開始", 1.day.ago)
      render_with_template(locals: { news:, latest: [ news, news("議程公布", 3.days.ago), news("夜市攤位招募", 7.days.ago) ] })
    end

    private

    def news(title, created_at)
      with_image(News.new(title:, slug: title, content: "<p>Registration is open.</p>", created_at:), :thumbnail)
    end
  end
end
