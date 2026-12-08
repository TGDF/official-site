# frozen_string_literal: true

require "test_helper"

module Admin
  # Passkeys belong to the default domain, so every sign-in step happens there, and the admin
  # opens only to an administrator holding one.
  class PasskeyAccessTest < ActionDispatch::IntegrationTest
    test "moves the sign-in page to the default domain" do
      get new_admin_user_session_path

      assert_redirected_to "http://#{Settings.site.default_domain}#{new_admin_user_session_path}"
    end

    test "asks Turbo to load the sign-in page in full, since it cannot follow a redirect to another host" do
      get new_admin_user_session_path, headers: { "X-Turbo-Request-Id" => "1" }

      assert_response :success
      assert_select "meta[name='turbo-visit-control'][content='reload']"
    end

    test "sends an administrator without a passkey to register one on the default domain" do
      sign_in create_administrator.tap { _1.passkeys.destroy_all }
      get admin_root_path

      assert_redirected_to new_admin_user_passkey_path
      get new_admin_user_passkey_path
      assert_redirected_to "http://#{Settings.site.default_domain}#{new_admin_user_passkey_path}"
    end

    test "shows an enrollment link without using it" do
      editor = AdminUser.create!(email: "editor@example.com")
      token = editor.generate_token_for(:enrollment)
      host! Settings.site.default_domain

      get admin_user_enrollment_path(token)

      assert_select "p", text: /editor@example.com/
      assert_equal editor, AdminUser.find_by_token_for(:enrollment, token)
    end

    test "signs in once through an enrollment link to register a passkey" do
      editor = AdminUser.create!(email: "editor@example.com")
      token = editor.generate_token_for(:enrollment)
      host! Settings.site.default_domain

      patch admin_user_enrollment_path(token)
      assert_redirected_to new_admin_user_passkey_path
      delete destroy_admin_user_session_path
      patch admin_user_enrollment_path(token)

      assert_redirected_to new_admin_user_session_path
      assert_equal I18n.t("admin_users.enrollments.expired"), flash[:alert]
    end

    test "asks a super admin for a passkey before resetting another administrator" do
      editor = create_administrator
      host! "admin.example.localhost"
      sign_in admin_users(:admin)

      patch reset_sign_in_admin_user_path(editor)

      assert_redirected_to new_admin_user_verification_path
      assert editor.passkeys.exists?
    end

    test "renames one of the administrator's own passkeys without a passkey check" do
      host! Settings.site.default_domain
      sign_in admin_users(:admin)

      patch admin_passkey_path(webauthn_credentials(:admin_passkey)), params: { webauthn_credential: { name: "1Password" } }

      assert_redirected_to admin_passkeys_path
      assert_equal "已更新通行金鑰", flash[:notice]
      assert_equal "1Password", webauthn_credentials(:admin_passkey).reload.name
    end

    test "never finds another administrator's passkey to rename" do
      editor_passkey = create_administrator.passkeys.first
      host! Settings.site.default_domain
      sign_in admin_users(:admin)

      patch admin_passkey_path(editor_passkey), params: { webauthn_credential: { name: "Mine now" } }

      assert_response :not_found
      assert_equal "iPhone", editor_passkey.reload.name
    end

    test "turns away a passkey check that carries no passkey" do
      host! Settings.site.default_domain
      sign_in admin_users(:admin)

      post admin_user_verification_path, params: { public_key_credential: "" }

      assert_redirected_to new_admin_user_verification_path
      assert_equal I18n.t("devise.failure.passkey_verification_failed"), flash[:alert]
    end
  end
end
