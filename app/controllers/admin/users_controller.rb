# frozen_string_literal: true

module Admin
  class UsersController < Admin::BaseController
    skip_before_action :require_tenant_site!
    before_action :require_super_admin!
    before_action :find_user, except: %i[index new create]

    def index
      @users = AdminUser.order(:id)
    end

    def new
      @user = AdminUser.new
    end

    def edit; end

    def create
      @user = AdminUser.new(user_params)
      return redirect_to(admin_users_path) if @user.save

      render :new, status: :unprocessable_content
    end

    def update
      return redirect_to(admin_users_path) if @user.update(user_params)

      render :edit, status: :unprocessable_content
    end

    # Signing yourself out of the admin for good is never what a super admin means to do.
    def deactivate
      return redirect_to(admin_users_path, alert: t(".self")) if @user == current_admin_user

      @user.deactivate
      redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence.presence
    end

    def reactivate
      @user.reactivate
      redirect_to admin_users_path
    end

    private

    def find_user
      @user = AdminUser.find(params[:id])
    end

    # A blank password on edit keeps the current one.
    def user_params
      permitted = params.require(:admin_user).permit(:email, :password, :password_confirmation, :super_admin)
      return permitted if @user.nil? || permitted[:password].present?

      permitted.except(:password, :password_confirmation)
    end
  end
end
