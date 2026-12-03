# frozen_string_literal: true

require "test_helper"

module Admin
  # Sites and feature flags shape every year's site, so only super admins reach them.
  class SuperAdminAreasTest < ActionDispatch::IntegrationTest
    setup do
      host! "admin.example.localhost"
      @editor = AdminUser.create!(email: "editor@example.com", password: "Passw0rd$")
    end

    test "turns away an administrator from the site list" do
      sign_in @editor
      get admin_sites_path

      assert_redirected_to admin_root_path
    end

    test "hides the feature flags from an administrator" do
      sign_in @editor
      get "/admin/flipper"

      assert_response :not_found
    end

    test "opens the feature flags to a super admin" do
      sign_in admin_users(:admin)
      get "/admin/flipper"

      assert_not_equal 404, response.status
    end

    test "leaves the system section out of an administrator's sidebar" do
      sign_in @editor
      get admin_root_path

      assert_select "a[href$='#{admin_sites_path}']", count: 0
    end

    test "shows the system section to a super admin" do
      sign_in admin_users(:admin)
      get admin_root_path

      assert_select "a[href$='#{admin_sites_path}']"
    end
  end
end
