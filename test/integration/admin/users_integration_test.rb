# frozen_string_literal: true

require "test_helper"

module Admin
  # Administrators are managed on a host no site owns, by super admins only.
  class UsersIntegrationTest < ActionDispatch::IntegrationTest
    include ActionMailer::TestHelper

    # Amazon SES refusing every message.
    class RejectingDelivery
      def initialize(_settings) = nil
      def deliver!(_mail) = raise(Aws::SESV2::Errors::MessageRejected.new(nil, "Email address is not verified."))
    end
    ActionMailer::Base.add_delivery_method :rejecting, RejectingDelivery

    setup do
      host! "admin.example.localhost"
      @editor = create_administrator
    end

    test "turns away an administrator who is not a super admin" do
      sign_in @editor
      get admin_users_path

      assert_redirected_to admin_root_path
      assert_equal I18n.t("admin.errors.super_admin_only"), flash[:alert]
    end

    test "mails a new administrator their enrollment link" do
      sign_in admin_users(:admin)

      assert_emails 1 do
        post admin_users_path, params: { admin_user: { email: "writer@example.com" } }
      end
      assert_equal [ "writer@example.com" ], ActionMailer::Base.deliveries.last.to
      assert_redirected_to admin_users_path
      assert_equal I18n.t("admin.users.enrollment.sent", email: "writer@example.com"), flash[:notice]
    end

    test "reports a link that could not be mailed" do
      sign_in admin_users(:admin)
      ActionMailer::Base.delivery_method = :rejecting

      assert_error_reported(Aws::SESV2::Errors::MessageRejected) do
        post admin_users_path, params: { admin_user: { email: "writer@example.com" } }
      end
      assert_redirected_to admin_users_path
      assert_equal I18n.t("admin.users.enrollment.failed", email: "writer@example.com"), flash[:alert]
    ensure
      ActionMailer::Base.delivery_method = :test
    end

    test "changes an administrator's email" do
      sign_in admin_users(:admin)
      patch admin_user_path(@editor), params: { admin_user: { email: "writer@example.com" } }

      assert_redirected_to admin_users_path
      assert_equal "已更新管理員", flash[:notice]
      assert_equal "writer@example.com", @editor.reload.email
    end

    test "says an administrator was deactivated, then reactivated" do
      sign_in admin_users(:admin)
      patch deactivate_admin_user_path(@editor)
      assert_equal "已停用管理員", flash[:notice]
      assert @editor.reload.deactivated?

      patch reactivate_admin_user_path(@editor)
      assert_equal "已恢復管理員", flash[:notice]
      assert_not @editor.reload.deactivated?
    end

    test "refuses to deactivate the signed-in super admin" do
      sign_in admin_users(:admin)
      patch deactivate_admin_user_path(admin_users(:admin))

      assert_equal I18n.t("admin.users.deactivate.self"), flash[:alert]
      assert_not admin_users(:admin).reload.deactivated?
    end

    test "refuses to demote the last active super admin" do
      sign_in admin_users(:admin)
      patch admin_user_path(admin_users(:admin)), params: { admin_user: { super_admin: "0" } }

      assert_response :unprocessable_content
      assert admin_users(:admin).reload.super_admin?
    end
  end
end
