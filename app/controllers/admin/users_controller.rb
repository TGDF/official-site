# frozen_string_literal: true

module Admin
  class UsersController < Admin::BaseController
    include PasskeyVerification

    skip_before_action :require_tenant_site!
    before_action :require_super_admin!
    before_action :find_user, except: %i[index new create]
    before_action -> { require_recent_passkey_verification(return_to: admin_users_url) }, only: :reset_sign_in

    def index
      @users = AdminUser.order(:id)
    end

    def new
      @user = AdminUser.new
    end

    def edit; end

    def create
      @user = AdminUser.new(user_params)
      return send_enrollment_link if @user.save

      render :new, status: :unprocessable_content
    end

    def update
      return redirect_to(admin_users_path, notice: notice_for(@user)) if @user.update(user_params)

      render :edit, status: :unprocessable_content
    end

    # Signing yourself out of the admin for good is never what a super admin means to do.
    def deactivate
      return redirect_to(admin_users_path, alert: t(".self")) if @user == current_admin_user

      return redirect_to(admin_users_path, notice: notice_for(@user)) if @user.deactivate

      redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence
    end

    def reactivate
      return redirect_to(admin_users_path, notice: notice_for(@user)) if @user.reactivate

      redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence
    end

    # A lost device or a leaked link: the administrator starts again from a new link. Your own
    # passkeys are managed on your passkey page instead.
    def reset_sign_in
      return redirect_to(admin_users_path, alert: t(".self")) if @user == current_admin_user

      @user.reset_sign_in!
      send_enrollment_link
    end

    private

    def find_user
      @user = AdminUser.find(params[:id])
    end

    # The link goes to the administrator's own mailbox only. A failed delivery is reported, and
    # resetting their sign-in sends a new link.
    def send_enrollment_link
      AdminUserMailer.enrollment(@user).deliver_now
      redirect_to admin_users_path, notice: t("admin.users.enrollment.sent", email: @user.email)
    rescue *ApplicationMailer::DELIVERY_ERRORS => e
      Rails.error.report(e)
      redirect_to admin_users_path, alert: t("admin.users.enrollment.failed", email: @user.email)
    end

    def user_params
      params.require(:admin_user).permit(:email, :super_admin)
    end
  end
end
