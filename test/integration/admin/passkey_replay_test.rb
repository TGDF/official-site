# frozen_string_literal: true

require "test_helper"

module Admin
  # The session is a cookie its holder keeps, so an old cookie sent with the passkey answer it
  # belonged to must not count again.
  class PasskeyReplayTest < ActionDispatch::IntegrationTest
    include PasskeyDevice

    setup do
      host! Settings.site.default_domain
      @admin = admin_users(:admin)
      add_device_passkey(@admin)
    end

    test "refuses a sign-in answer that already signed in" do
      answer, cookie = answer_challenge(@admin, admin_user_passkey_authentication_options_path)
      post admin_user_session_path, params: answer
      assert_redirected_to admin_root_path
      delete destroy_admin_user_session_path

      restore cookie
      post admin_user_session_path, params: answer

      assert_signed_out
    end

    test "refuses a sign-in answer to a challenge older than five minutes" do
      answer, = answer_challenge(@admin, admin_user_passkey_authentication_options_path)

      travel 5.minutes + 1.second
      post admin_user_session_path, params: answer

      assert_signed_out
    end

    test "refuses a passkey check answer that already passed" do
      sign_in @admin
      answer, cookie = answer_challenge(@admin, options_admin_user_verification_path)
      post admin_user_verification_path, params: answer
      assert_redirected_to admin_passkeys_path

      restore cookie
      post admin_user_verification_path, params: answer

      assert_redirected_to new_admin_user_verification_path
    end

    test "refuses a passkey check answer to a challenge older than five minutes" do
      sign_in @admin
      answer, = answer_challenge(@admin, options_admin_user_verification_path)

      travel 5.minutes + 1.second
      post admin_user_verification_path, params: answer

      assert_redirected_to new_admin_user_verification_path
    end

    test "signs in again with a new answer from the same passkey" do
      2.times do
        answer, = answer_challenge(@admin, admin_user_passkey_authentication_options_path)
        post admin_user_session_path, params: answer

        assert_redirected_to admin_root_path
        delete destroy_admin_user_session_path
      end
    end

    private

    def restore(cookie)
      cookie.each { |name, value| cookies[name] = value }
    end

    def assert_signed_out
      get admin_passkeys_path

      assert_redirected_to new_admin_user_session_path
    end
  end
end
