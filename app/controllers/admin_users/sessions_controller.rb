# frozen_string_literal: true

module AdminUsers
  # Passkey sign-in on the default domain, which may return to a year's host afterwards.
  class SessionsController < Devise::SessionsController
    include PasskeyVerification
    include Devise::Webauthn::PublicKeyCredentialParam

    before_action :require_default_domain, only: :new

    def create
      self.resource = warden.authenticate!(auth_options)
      sign_in(resource_name, resource)
      mark_passkey_verified
      record_passkey_use
      redirect_to after_sign_in_path_for(resource), allow_other_host: true
    end

    private

    # devise-webauthn's sign-in reports the administrator, not which passkey signed; the
    # credential it verified names that passkey.
    def record_passkey_use
      resource.passkeys.find_by(external_id: public_key_credential_param["id"])&.touch(:last_used_at)
    end
  end
end
