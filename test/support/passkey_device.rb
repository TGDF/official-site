# frozen_string_literal: true

require "webauthn/fake_client"

# A device holding an administrator's passkey, for request tests to sign in and pass passkey checks with.
module PasskeyDevice
  def add_device_passkey(admin)
    credential = WebAuthn::Credential.from_create(passkey_device.create(rp_id: host, user_verified: true))
    admin.passkeys.create!(name: "MacBook", external_id: credential.id, public_key: credential.public_key, sign_count: 0,
                           authentication_factor: :first_factor, discoverable: true, uv_initialized: true)
  end

  # The answer to the challenge the path gives, and the cookies it belongs to. A synced passkey never
  # counts its uses, so the signature counter stays at zero.
  def answer_challenge(admin, options_path)
    post options_path
    credential = passkey_device.get(challenge: response.parsed_body["challenge"], rp_id: host, user_verified: true, sign_count: 0,
                                    user_handle: WebAuthn.configuration.encoder.decode(admin.ensure_webauthn_id!))
    [ { public_key_credential: credential.to_json }, cookies.to_hash ]
  end

  def sign_in_with_passkey(admin)
    answer, = answer_challenge(admin, admin_user_passkey_authentication_options_path)
    post admin_user_session_path, params: answer
  end

  private

  def passkey_device = @passkey_device ||= WebAuthn::FakeClient.new(Settings.site.default_origin)
end
