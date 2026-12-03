# frozen_string_literal: true

require "test_helper"

module Admin
  class DeactivatedAdminTest < ActionDispatch::IntegrationTest
    setup do
      @editor = AdminUser.create!(email: "editor@example.com", password: "Passw0rd$")
    end

    test "refuses to sign in a deactivated administrator" do
      @editor.deactivate
      post admin_user_session_path, params: { admin_user: { email: @editor.email, password: "Passw0rd$" } }
      follow_redirect!

      assert_equal new_admin_user_session_path, path
      assert_select "*", text: I18n.t("devise.failure.deactivated")
    end

    test "signs out an administrator deactivated mid-session" do
      sign_in @editor
      get admin_root_path
      assert_response :success

      @editor.deactivate
      get admin_root_path

      assert_redirected_to new_admin_user_session_path
    end
  end
end
