# frozen_string_literal: true

module System
  module Admin
    module NewsData
      def create_two_news
        author = admin_users(:admin)
        News.create!(title: "News 1", slug: "news-1", content: "content 1", status: "published", author:, thumbnail: fixture_file_upload("TGDF.png"))
        News.create!(title: "News 2", slug: "news-2", content: "content 2", status: "published", author:, thumbnail: fixture_file_upload("TGDF.png"))
      end
    end
  end
end
