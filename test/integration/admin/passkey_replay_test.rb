# frozen_string_literal: true

require "test_helper"
require "webauthn/fake_client"

module Admin
  # The session is a cookie its holder keeps, so an old cookie sent with the passkey answer it
  # belonged to must not count again.
  class PasskeyReplayTest < ActionDispatch::IntegrationTest
    setup do
      host! Settings.site.default_domain
      @allowed_origins = WebAuthn.configuration.allowed_origins
      WebAuthn.configuration.allowed_origins = [ "http://#{host}" ]
      @admin = admin_users(:admin)
      @device = WebAuthn::FakeClient.new("http://#{host}")
      add_device_passkey
    end

    teardown { WebAuthn.configuration.allowed_origins = @allowed_origins }

    test "refuses a sign-in answer that already signed in" do
      answer, cookie = answer_challenge(admin_user_passkey_authentication_options_path)
      post admin_user_session_path, params: answer
      assert_redirected_to admin_root_path
      delete destroy_admin_user_session_path

      restore cookie
      post admin_user_session_path, params: answer

      assert_signed_out
    end

    test "refuses a sign-in answer to a challenge older than five minutes" do
      answer, = answer_challenge(admin_user_passkey_authentication_options_path)

      travel 5.minutes + 1.second
      post admin_user_session_path, params: answer

      assert_signed_out
    end

    test "refuses a passkey check answer that already passed" do
      sign_in @admin
      answer, cookie = answer_challenge(options_admin_user_verification_path)
      post admin_user_verification_path, params: answer
      assert_redirected_to admin_passkeys_path

      restore cookie
      post admin_user_verification_path, params: answer

      assert_redirected_to new_admin_user_verification_path
    end

    test "refuses a passkey check answer to a challenge older than five minutes" do
      sign_in @admin
      answer, = answer_challenge(options_admin_user_verification_path)

      travel 5.minutes + 1.second
      post admin_user_verification_path, params: answer

      assert_redirected_to new_admin_user_verification_path
    end

    test "signs in again with a new answer from the same passkey" do
      2.times do
        answer, = answer_challenge(admin_user_passkey_authentication_options_path)
        post admin_user_session_path, params: answer

        assert_redirected_to admin_root_path
        delete destroy_admin_user_session_path
      end
    end

    private

    def add_device_passkey
      credential = WebAuthn::Credential.from_create(@device.create(rp_id: host, user_verified: true))
      @admin.passkeys.create!(name: "MacBook", external_id: credential.id, public_key: credential.public_key, sign_count: 0,
                              authentication_factor: :first_factor, discoverable: true, uv_initialized: true)
    end

    # A synced passkey never counts its uses, so the signature counter cannot tell a replay.
    def answer_challenge(options_path)
      post options_path
      credential = @device.get(challenge: response.parsed_body["challenge"], rp_id: host, user_verified: true, sign_count: 0,
                               user_handle: WebAuthn.configuration.encoder.decode(@admin.ensure_webauthn_id!))
      [ { public_key_credential: credential.to_json }, cookies.to_hash ]
    end

    def restore(cookie)
      cookie.each { |name, value| cookies[name] = value }
    end

    def assert_signed_out
      get admin_passkeys_path

      assert_redirected_to new_admin_user_session_path
    end
  end
end
