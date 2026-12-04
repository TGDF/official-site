# frozen_string_literal: true

require "test_helper"

module Admin
  class DeactivatedAdminTest < ActionDispatch::IntegrationTest
    setup do
      @editor = create_administrator
    end

    test "refuses an enrollment link to a deactivated administrator" do
      @editor.deactivate
      host! Settings.site.default_domain
      patch admin_user_enrollment_path(@editor.generate_token_for(:enrollment))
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
