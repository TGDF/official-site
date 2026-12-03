# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminProfilesTest < ApplicationSystemTestCase
    setup { sign_in admin_users(:admin) }

    test "edits the password" do
      visit edit_admin_profile_path
      fill_in "admin_user_current_password", with: "Passw0rd$"
      fill_in "admin_user_password", with: "new_password"
      fill_in "admin_user_password_confirmation", with: "new_password"
      click_on "更新管理員"

      assert_text "總覽"
      assert admin_users(:admin).reload.valid_password?("new_password")
    end
  end
end
