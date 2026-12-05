# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class UsersWithJavaScriptTest < JavaScriptSystemTestCase
    # Administrators are managed on a host no site owns.
    setup do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "makes an administrator a super admin" do
      create_administrator

      visit admin_users_path
      click_on_row "editor@example.com", "編輯"
      check_in_form :admin_user, :super_admin
      submit_with "更新管理員"

      assert AdminUser.find_by!(email: "editor@example.com").super_admin?
    end
  end
end
