# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class SliderSizeWithJavascriptTest < JavaScriptSystemTestCase
    test "draws the slides at 2:1 once the year chooses it" do
      sign_in admin_users(:admin)
      visit edit_admin_options_path
      select_option "1920×960（2:1）", from: "site_slider_two_to_one"
      click_on "更新網站", match: :first
      assert_text "已更新網站"
      visit root_path(lang: :en)

      assert_selector "ui-carousel img[width='1920'][height='960']"
    end
  end
end
