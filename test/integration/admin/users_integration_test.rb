# frozen_string_literal: true

require "test_helper"

module Admin
  # Administrators are managed on a host no site owns, by super admins only.
  class UsersIntegrationTest < ActionDispatch::IntegrationTest
    setup do
      host! "admin.example.localhost"
      @editor = AdminUser.create!(email: "editor@example.com", password: "Passw0rd$")
    end

    test "turns away an administrator who is not a super admin" do
      sign_in @editor
      get admin_users_path

      assert_redirected_to admin_root_path
      assert_equal I18n.t("admin.errors.super_admin_only"), flash[:alert]
    end

    test "keeps the password when the edit leaves it blank" do
      sign_in admin_users(:admin)
      patch admin_user_path(@editor), params: { admin_user: { email: "writer@example.com", password: "", password_confirmation: "" } }

      assert_redirected_to admin_users_path
      assert @editor.reload.valid_password?("Passw0rd$")
      assert_equal "writer@example.com", @editor.email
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
