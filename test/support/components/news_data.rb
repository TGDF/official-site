# frozen_string_literal: true

module Components
  # News the component tests render; each test names only the attributes it asserts on.
  module NewsData
    def create_news(title:, content: "<p>歡迎報名</p>", created_at: Time.current)
      News.create!(title:, slug: "component-news", content:, created_at:, author: admin_users(:admin),
                   thumbnail: fixture_file_upload("TGDF.png"))
    end
  end
end
