# frozen_string_literal: true

module AdminUsers
  # Passkey sign-in on the default domain, which may return to a year's host afterwards.
  class SessionsController < Devise::SessionsController
    include PasskeyVerification
    include Devise::Webauthn::PublicKeyCredentialParam

    before_action :remember_admin_host, only: :new
    before_action :require_default_domain, only: :new

    def create
      self.resource = warden.authenticate!(auth_options)
      sign_in(resource_name, resource)
      mark_passkey_verified
      record_passkey_use
      redirect_to after_sign_in_path_for(resource), allow_other_host: true
    end

    private

    # The sign-in page opened on a year's host, as signing out there does, returns to that year's
    # admin; a page there that asked for the sign-in is already remembered and stays.
    def remember_admin_host
      return if request.host == default_domain || URI(session[:admin_return_url].to_s).host == request.host

      session[:admin_return_url] = admin_root_url
    end

    # devise-webauthn's sign-in reports the administrator, not which passkey signed; the
    # credential it verified names that passkey.
    def record_passkey_use
      resource.passkeys.find_by(external_id: public_key_credential_param["id"])&.touch(:last_used_at)
    end
  end
end
