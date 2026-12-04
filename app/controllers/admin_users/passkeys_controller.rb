# frozen_string_literal: true

module AdminUsers
  # Registers and deletes an administrator's passkeys; the first one needs no check, since
  # there is no passkey yet to check with.
  class PasskeysController < Devise::PasskeysController
    include PasskeyVerification

    before_action :require_default_domain, only: :new
    before_action :require_verification_once_enrolled

    # The last passkey is the only way back in, so it stays until another replaces it.
    def destroy
      return redirect_to(admin_passkeys_path, alert: t("admin_users.passkeys.last")) if resource.passkeys.one?

      super
    end

    private

    def require_verification_once_enrolled
      require_recent_passkey_verification if resource.passkeys.exists?
    end

    def after_update_path = admin_passkeys_path
  end
end
