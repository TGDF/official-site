# frozen_string_literal: true

# Adding or removing a passkey and resetting another administrator change who can sign in,
# so a stolen session alone must not do them: they need a passkey used in the last minutes.
module PasskeyVerification
  extend ActiveSupport::Concern

  WINDOW = 5.minutes

  private

  def passkey_verified_recently?
    verified_at = warden.session(:admin_user)["passkey_verified_at"]
    verified_at.present? && Time.zone.at(verified_at) > WINDOW.ago
  end

  def mark_passkey_verified
    warden.session(:admin_user)["passkey_verified_at"] = Time.current.to_i
  end

  # A change sent as a form returns to the page it came from; the check itself moves to the
  # default domain on its own.
  def require_recent_passkey_verification(return_to: request.get? ? request.url : request.referer)
    return if passkey_verified_recently?

    session[:passkey_verification_return_url] = return_to
    redirect_to new_admin_user_verification_path
  end
end
