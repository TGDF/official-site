# frozen_string_literal: true

module Templates
  # @display theme front
  # A page reading one article beside its related entries: side by side on large screens, the
  # related entries below the article on smaller ones.
  #
  # - Level: Template
  # - Used in: none yet; app/views/news/show.html.erb and app/views/admin/news/preview.html.erb are to fill it
  class ArticleComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A news article beside the latest news.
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
