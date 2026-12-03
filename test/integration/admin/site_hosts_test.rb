# frozen_string_literal: true

require "test_helper"

module Admin
  class SiteHostsTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "edits the site options when the host belongs to a site" do
      assert_equal 200, get(edit_admin_options_path)
    end

    test "hides the site list when the host belongs to a site" do
      assert_equal 404, get(admin_sites_path)
    end

    test "lists the sites when no site owns the host" do
      host! "admin.example.localhost"

      assert_equal 200, get(admin_sites_path)
    end

    test "hides the site options when no site owns the host" do
      host! "admin.example.localhost"

      assert_equal 404, get(edit_admin_options_path)
    end

    test "sends site content back to the dashboard when no site owns the host" do
      host! "admin.example.localhost"
      get admin_sponsors_path

      assert_redirected_to admin_root_path
    end
  end
end
