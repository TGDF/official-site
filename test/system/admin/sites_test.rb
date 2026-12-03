# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SitesTest < ApplicationSystemTestCase
    # The site list is served only on a host no site owns.
    setup do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
    end

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    test "lists every site" do
      other = sites(:other)

      visit admin_sites_path

      # The sidebar names every site too, so look in the list itself.
      within("table") do
        assert_text sites(:main).name
        assert_text other.name
      end
    end

    test "creates a site" do
      visit new_admin_site_path
      fill_in "site_name", with: "Example"
      fill_in "site_domain", with: "example.com"
      fill_in "site_tenant_name", with: "example"
      click_on "新增網站"

      assert_current_path admin_sites_path
      within("table") { assert_text "example.com" }
    end

    test "edits a site" do
      visit edit_admin_site_path(sites(:main))
      fill_in "site_name", with: "Renamed Site"
      click_on "更新網站"

      assert_current_path admin_sites_path
      within("table") { assert_text "Renamed Site" }
    end

    test "destroys a site" do
      Site.create!(name: "Removed Site", domain: "removed.example.localhost", tenant_name: "removed")

      visit admin_sites_path
      click_on_row "Removed Site", "刪除"

      assert_current_path admin_sites_path
      within("table") { assert_no_text "Removed Site" }
    end
  end
end
