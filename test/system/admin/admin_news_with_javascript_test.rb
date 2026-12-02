# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AdminNewsWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in create(:admin_user) }

    test "adds a news" do
      visit new_admin_news_path
      fill_in "news_title", with: "Example"
      fill_in "news_slug", with: "example"
      fill_in_rich_text "news_content", with: "Example Content"
      attach_file "news_thumbnail", file_fixture("TGDF.png")
      click_on "新增新聞"

      assert_table text: "Example"
    end
  end
end
