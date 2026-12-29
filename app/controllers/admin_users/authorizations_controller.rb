# frozen_string_literal: true

module AdminUsers
  # Asks an administrator whether an agent may act for them. A token outlives the session that approved
  # it, so approving takes a passkey used in the last minutes, as other changes to who can sign in do.
  class AuthorizationsController < Doorkeeper::AuthorizationsController
    include PasskeyVerification

    layout "admin_login"

    skip_before_action :ensure_site_created!
    prepend_before_action :require_verified_administrator

    helper_method :agent_host, :local_agent?

    private

    def require_verified_administrator
      return sign_in_first unless admin_user_signed_in?
      return redirect_to(new_admin_user_passkey_path) unless current_admin_user.passkeys.exists?

      require_recent_passkey_verification
    end

    def sign_in_first
      session[:admin_return_url] = request.url if request.get? || request.head?
      redirect_to new_admin_user_session_path
    end

    # Where the approval is sent, which an agent cannot make up as it can its name.
    def agent_host = URI(pre_auth.redirect_uri).host

    # Any program on the administrator's computer can claim to be a local agent.
    def local_agent? = Doorkeeper::OAuth::Helpers::URIChecker.loopback_uri?(URI(pre_auth.redirect_uri))
  end
end
