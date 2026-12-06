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
      click_on "新增管理員"

      assert_current_path admin_users_path
      assert_equal [ "editor@example.com" ], ActionMailer::Base.deliveries.last.to
    end

    test "deactivates and reactivates an administrator" do
      create_administrator

      visit admin_users_path
      click_on_row "editor@example.com", "停用"
      assert AdminUser.find_by!(email: "editor@example.com").deactivated?

      click_on_row "editor@example.com", "恢復"
      assert_not AdminUser.find_by!(email: "editor@example.com").deactivated?
    end
  end
end
