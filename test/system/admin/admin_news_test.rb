# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminNewsTest < ApplicationSystemTestCase
    setup { sign_in create(:admin_user) }

    test "lists every news" do
      news = create_list(:news, 5)

      visit admin_news_index_path

      news.each { |item| assert_text item.title }
    end

    test "edits a news" do
      news = create(:news)

      visit edit_admin_news_path(news)
      fill_in "news_title", with: "New News Name"
      click_on "更新新聞"

      assert_text "New News Name"
    end

    test "deletes a news" do
      news = create(:news)

      visit admin_news_index_path
      within first("td", text: news.title).first(:xpath, ".//..") do
        click_on "刪除"
      end

      assert_no_text news.title
    end

    test "shows a news in preview mode" do
      news = create(:news)

      visit preview_admin_news_path(news)

      assert_text news.title
    end
  end
end
