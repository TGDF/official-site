# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class NewsWithJavaScriptTest < JavaScriptSystemTestCase
    include System::Admin::NewsData

    setup { sign_in_through_form }

    test "creates a news" do
      visit_admin "新增", group: "新聞"
      fill_in_form :news, title: "News 3", slug: "news-3", content: "content 3"
      attach_in_form :news, thumbnail: "TGDF.png"
      submit_with "新增新聞"

      assert_css "tr td", text: "News 3"
    end

    test "updates a news" do
      create_two_news

      visit_admin "列表", group: "新聞"
      click_on "News 1"
      fill_in_form :news, title: "News 3", slug: "news-3", content: "content 3"
      submit_with "更新新聞"

      assert_css "tr td", text: "News 3"
      assert_css "tr td", text: "News 2"
    end
  end
end
