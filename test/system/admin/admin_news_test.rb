# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminNewsTest < ApplicationSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "lists every news" do
      listed = [ news(:published), news(:draft) ]

      visit admin_news_index_path

      listed.each { |item| assert_text item.title }
    end

    test "edits a news" do
      news = news(:published)

      visit edit_admin_news_path(news)
      fill_in "news_title", with: "New News Name"
      click_on "更新新聞"

      assert_text "New News Name"
    end

    test "deletes a news" do
      news = news(:published)

      visit admin_news_index_path
      click_on_row news.title, "刪除"

      assert_no_text news.title
    end

    test "shows a news in preview mode" do
      news = news(:draft)

      visit preview_admin_news_path(news)

      assert_text news.title
      assert_selector "aside a", text: news(:published).title
    end
  end
end
