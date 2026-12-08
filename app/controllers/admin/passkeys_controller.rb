# frozen_string_literal: true

module Admin
  # The administrator's own passkeys, which they may rename to tell their devices apart;
  # adding and deleting them is passkey registration's work. A name changes nobody's access,
  # so renaming asks for no passkey check.
  class PasskeysController < Admin::BaseController
    skip_before_action :require_tenant_site!
    before_action :require_default_domain
    before_action :find_passkey, only: %i[edit update]

    def index
      @passkeys = current_admin_user.passkeys.order(:created_at)
    end

    def edit; end

    def update
      return redirect_to(admin_passkeys_path, notice: notice_for(@passkey)) if @passkey.update(passkey_params)

      render :edit, status: :unprocessable_content
    end

    private

    def find_passkey
      @passkey = current_admin_user.passkeys.find(params[:id])
    end

    def passkey_params
      params.require(:webauthn_credential).permit(:name)
    end
  end
end
