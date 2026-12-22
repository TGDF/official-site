# frozen_string_literal: true

require "test_helper"

module Admin
  # A year's host shares the session cookie with every other tgdf.tw subdomain, so SameSite alone
  # does not stop a page there from sending an administrator's browser to the admin.
  class ForgedRequestsTest < ActionDispatch::IntegrationTest
    setup do
      ActionController::Base.allow_forgery_protection = true
      host! Settings.site.default_domain
      sign_in admin_users(:admin)
      get new_admin_user_path
    end

    teardown { ActionController::Base.allow_forgery_protection = false }

    test "refuses a change sent without the form's token" do
      assert_no_difference -> { AdminUser.count } do
        post admin_users_path, params: { admin_user: { email: "intruder@example.com", super_admin: "1" } }
      end

      assert_response :unprocessable_content
    end

    test "starts a passkey check only from its own page" do
      get new_admin_user_verification_path
      options_url = css_select("webauthn-get").first["data-options-url"]

      post options_admin_user_verification_path
      assert_response :unprocessable_content

      post options_url
      assert_response :success
      assert response.parsed_body["challenge"]
    end
  end
end
