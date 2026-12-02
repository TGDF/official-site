# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class NewsTest < ApplicationSystemTestCase
    include System::Admin::NewsData

    setup { sign_in_through_form }

    test "lists the news" do
      create_two_news

      visit_admin "列表", group: "新聞"

      assert_css "tr td", text: "News 1"
      assert_css "tr td", text: "News 2"
    end

    test "deletes a news" do
      create_two_news

      visit_admin "列表", group: "新聞"
      click_on_row "News 1", "刪除"

      assert_css "tr td", text: "News 2"
    end
  end
end
