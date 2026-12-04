# frozen_string_literal: true

module AdminUsers
  # Passkey sign-in on the default domain, which may return to a year's host afterwards.
  class SessionsController < Devise::SessionsController
    include PasskeyVerification

    before_action :require_default_domain, only: :new

    def create
      self.resource = warden.authenticate!(auth_options)
      sign_in(resource_name, resource)
      mark_passkey_verified
      redirect_to after_sign_in_path_for(resource), allow_other_host: true
    end
  end
end
