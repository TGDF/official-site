# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # Registering, using and removing passkeys in Chrome, with a virtual authenticator standing
  # in for the device.
  class PasskeyManagementWithJavaScriptTest < JavaScriptSystemTestCase
    include System::Passkeys

    setup do
      on_default_domain
      @authenticator = add_virtual_authenticator
    end

    teardown do
      @authenticator.remove!
      Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"
    end

    test "registers a first passkey through an enrollment link" do
      editor = AdminUser.create!(email: "editor@example.com")

      visit admin_user_enrollment_path(editor.generate_token_for(:enrollment))
      click_on "開始設定"
      fill_in "名稱", with: "iPhone"
      click_on "建立通行金鑰"

      assert_text "已新增通行金鑰。"
      assert_current_path admin_passkeys_path
      assert_equal [ "iPhone" ], editor.passkeys.pluck(:name)
    end

    test "returns to the year's page the administrator came from after signing in" do
      add_passkey(@authenticator, admin_users(:admin))
      Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"

      visit admin_speakers_path
      assert_current_path %r{\Ahttp://#{Settings.site.default_domain}:\d+#{new_admin_user_session_path}\z}, url: true
      click_on "使用通行金鑰登入"

      assert_current_path %r{\Ahttp://#{TEST_SITE_DOMAIN}:\d+#{admin_speakers_path}\z}, url: true
    end

    test "returns to the year's admin when its sign-in page is opened directly, as signing out does" do
      add_passkey(@authenticator, admin_users(:admin))
      Capybara.app_host = "http://#{sites(:other).domain}"
      visit admin_speakers_path
      Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"

      visit new_admin_user_session_path
      click_on "使用通行金鑰登入"

      assert_current_path %r{\Ahttp://#{TEST_SITE_DOMAIN}:\d+#{admin_root_path}\z}, url: true
    end

    test "asks for a passkey before resetting another administrator" do
      add_passkey(@authenticator, admin_users(:admin))
      create_administrator
      sign_in admin_users(:admin)
      Capybara.app_host = "http://admin.example.localhost"
      visit admin_users_path

      reset_on_row "editor@example.com"
      click_on "使用通行金鑰驗證"
      assert_current_path %r{admin\.example\.localhost:\d+#{admin_users_path}\z}, url: true
      assert_text "已確認身分，請在 5 分鐘內再執行一次剛才的變更"
      reset_on_row "editor@example.com"

      assert_text "已把設定連結寄到 editor@example.com"
      assert_equal [ "editor@example.com" ], ActionMailer::Base.deliveries.last.to
      assert_empty AdminUser.find_by!(email: "editor@example.com").passkeys
    end

    test "deletes a passkey after a passkey check, but never the last one" do
      add_passkey(@authenticator, admin_users(:admin), name: "iPad")
      sign_in admin_users(:admin)
      visit admin_passkeys_path

      delete_on_row "MacBook"
      click_on "使用通行金鑰驗證"
      assert_current_path admin_passkeys_path
      assert_text "已確認身分，請在 5 分鐘內再執行一次剛才的變更"
      assert admin_users(:admin).passkeys.find_by!(name: "iPad").last_used_at
      delete_on_row "MacBook"

      assert_text "已刪除通行金鑰。"
      assert_equal [ "iPad" ], admin_users(:admin).passkeys.pluck(:name)
      within("table") { assert_no_button "刪除" }
    end

    private

    def delete_on_row(name)
      click_on_row name, "刪除"
      within("[role=alertdialog][data-open]") { click_on "刪除" }
    end

    def reset_on_row(email)
      click_on_row email, "重設登入方式"
      within("[role=alertdialog][data-open]") { click_on "重設登入方式" }
    end
  end
end
