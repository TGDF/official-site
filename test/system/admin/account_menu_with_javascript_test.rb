# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AccountMenuWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_as_admin }

    test "opens the passkeys from the account menu" do
      open_account_menu
      click_on "通行金鑰"

      assert_current_path admin_passkeys_path
      assert_text "MacBook"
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
      assert_no_link "登出"
      find("button[aria-label='帳號']").click
    end
  end
end
