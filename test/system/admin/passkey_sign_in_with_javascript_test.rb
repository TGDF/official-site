# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class PasskeySignInWithJavaScriptTest < JavaScriptSystemTestCase
    include System::Passkeys

    setup do
      on_default_domain
      @authenticator = add_virtual_authenticator
    end

    teardown do
      @authenticator.remove!
      Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"
    end

    test "signs in with a passkey alone, recording when that passkey was used" do
      passkey = add_passkey(@authenticator, admin_users(:admin))

      visit new_admin_user_session_path
      click_on "使用通行金鑰登入"

      assert_no_current_path new_admin_user_session_path
      assert_equal 1, admin_users(:admin).reload.sign_in_count
      assert passkey.reload.last_used_at
      assert_nil webauthn_credentials(:admin_passkey).last_used_at
    end

    test "turns away a deactivated administrator holding a passkey" do
      admin = AdminUser.create!(email: "former@example.com", deactivated_at: Time.current)
      add_passkey(@authenticator, admin)

      visit new_admin_user_session_path
      execute_script("document.body.dataset.leaving = ''")
      click_on "使用通行金鑰登入"

      # The refusal comes back to the same path, so wait for the page itself to be replaced: a query
      # that meets the page as it goes fails in Chrome without a retry.
      page.document.synchronize { raise Capybara::ExpectationNotMet if evaluate_script("document.body.hasAttribute('data-leaving')") }
      assert_text "帳號已停用"
      assert_current_path new_admin_user_session_path
    end
  end
end
