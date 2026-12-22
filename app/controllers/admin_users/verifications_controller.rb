# frozen_string_literal: true

module AdminUsers
  # Asks a signed-in administrator for one of their own passkeys before a change to who can
  # sign in, then returns to that change.
  class VerificationsController < ApplicationController
    include PasskeyVerification
    include Devise::Webauthn::ChallengeStoreAccess
    include Devise::Webauthn::PublicKeyCredentialParam

    layout "admin_login"

    skip_before_action :ensure_site_created!

    before_action :authenticate_admin_user!
    before_action :require_default_domain, only: :new

    def new; end

    def options
      options = WebAuthn::Credential.options_for_get(
        allow: current_admin_user.passkeys.pluck(:external_id), user_verification: "required"
      )
      challenge_store.write(:passkey_verification, options.challenge)
      render json: options
    end

    def create
      verify_passkey
      mark_passkey_verified
      redirect_to verified_return_url, allow_other_host: true, flash: { info: t(".verified", minutes: WINDOW.in_minutes.to_i) }
    rescue WebAuthn::Error, ActiveRecord::RecordNotFound
      redirect_to new_admin_user_verification_path, alert: t("devise.failure.passkey_verification_failed")
    end

    private

    def verify_passkey
      raise WebAuthn::Error if public_key_credential_param.nil?

      credential = WebAuthn::Credential.from_get(public_key_credential_param)
      passkey = current_admin_user.passkeys.find_by!(external_id: credential.id)
      credential.verify(challenge_store.consume(:passkey_verification), public_key: passkey.public_key,
                                                                        sign_count: passkey.sign_count, user_verification: true)
      passkey.update!(sign_count: credential.sign_count, last_used_at: Time.current)
    end

    def verified_return_url
      url = session.delete(:passkey_verification_return_url)
      admin_host_url?(url) ? url : admin_passkeys_path
    end
  end
end
