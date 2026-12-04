# frozen_string_literal: true

require "application_system_test_case"

module Admin
  # Passkeys are listed on the default domain, where their owner tells them apart by name.
  class PasskeysTest < ApplicationSystemTestCase
    setup do
      Capybara.app_host = "http://#{Settings.site.default_domain}"
      sign_in admin_users(:admin)
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "renames a passkey after the password manager that holds it" do
      visit admin_passkeys_path
      click_on_row "MacBook", "編輯"
      fill_in "webauthn_credential_name", with: "1Password"
      click_on "更新通行金鑰"

      within("table") { assert_text "1Password" }
    end

    test "shows a dash for a passkey whose use was never recorded" do
      visit admin_passkeys_path

      within(:xpath, "//tr[td='MacBook']") { assert_text "—" }
    end
  end
end
