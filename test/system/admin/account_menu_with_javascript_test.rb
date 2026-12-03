# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AccountMenuWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    test "opens the profile from the account menu" do
      open_account_menu
      click_on "個人資料"

      assert_current_path edit_admin_profile_path
    end

    test "signs out from the account menu" do
      open_account_menu
      click_on "登出"

      assert_current_path new_admin_user_session_path
      visit admin_root_path
      assert_current_path new_admin_user_session_path
    end

    private

    def open_account_menu
      find("button[aria-label='帳號']").click
    end
  end
end
