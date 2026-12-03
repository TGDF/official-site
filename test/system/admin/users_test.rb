# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class UsersTest < ApplicationSystemTestCase
    # Administrators are managed on a host no site owns.
    setup do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "adds an administrator" do
      visit new_admin_user_path
      fill_in "admin_user_email", with: "editor@example.com"
      fill_in "admin_user_password", with: "Passw0rd$"
      fill_in "admin_user_password_confirmation", with: "Passw0rd$"
      click_on "新增管理員"

      within("table") { assert_text "editor@example.com" }
    end

    test "makes an administrator a super admin" do
      AdminUser.create!(email: "editor@example.com", password: "Passw0rd$")

      visit admin_users_path
      click_on_row "editor@example.com", "編輯"
      check "admin_user_super_admin"
      click_on "更新管理員"

      assert AdminUser.find_by!(email: "editor@example.com").super_admin?
    end

    test "deactivates and reactivates an administrator" do
      AdminUser.create!(email: "editor@example.com", password: "Passw0rd$")

      visit admin_users_path
      click_on_row "editor@example.com", "停用"
      assert AdminUser.find_by!(email: "editor@example.com").deactivated?

      click_on_row "editor@example.com", "恢復"
      assert_not AdminUser.find_by!(email: "editor@example.com").deactivated?
    end
  end
end
