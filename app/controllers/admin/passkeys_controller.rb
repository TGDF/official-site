# frozen_string_literal: true

module Admin
  # The administrator's own passkeys; adding and deleting them is passkey registration's work.
  class PasskeysController < Admin::BaseController
    skip_before_action :require_tenant_site!
    before_action :require_default_domain

    def index
      @passkeys = current_admin_user.passkeys.order(:created_at)
    end
  end
end
