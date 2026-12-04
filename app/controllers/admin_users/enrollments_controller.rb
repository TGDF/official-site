# frozen_string_literal: true

module AdminUsers
  # An enrollment link signs an administrator in once, to register a passkey. Opening it only
  # shows a button, so a chat app previewing the link does not use it up.
  class EnrollmentsController < ApplicationController
    layout "admin_login"

    skip_before_action :ensure_site_created!

    before_action :require_default_domain, only: :show
    before_action :find_admin_user

    def show; end

    def update
      sign_in(:admin_user, @admin_user)
      redirect_to new_admin_user_passkey_path
    end

    private

    def find_admin_user
      @admin_user = AdminUser.find_by_token_for(:enrollment, params[:token])
      redirect_to new_admin_user_session_path, alert: t("admin_users.enrollments.expired") if @admin_user.nil?
    end
  end
end
