# frozen_string_literal: true

module AdminUsers
  # Asks an administrator whether an agent may act for them. A token outlives the session that approved
  # it, so approving takes a passkey used in the last minutes, as other changes to who can sign in do.
  class AuthorizationsController < Doorkeeper::AuthorizationsController
    include PasskeyVerification

    layout "admin_login"

    skip_before_action :ensure_site_created!
    prepend_before_action :require_verified_administrator

    helper_method :return_address, :local_agent?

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

    # Where the approval is sent, which an agent cannot make up as it can its name: a host, or the
    # scheme an app on the device opens for.
    def return_address = redirect_uri.is_a?(URI::HTTP) ? redirect_uri.host : "#{redirect_uri.scheme}:"

    # Any program on the administrator's device can listen on it or open for a scheme.
    def local_agent? = !redirect_uri.is_a?(URI::HTTP) || Doorkeeper::OAuth::Helpers::URIChecker.loopback_uri?(redirect_uri)

    def redirect_uri = URI(pre_auth.redirect_uri)
  end
end
