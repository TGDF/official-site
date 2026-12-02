# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminOptionsTest < ApplicationSystemTestCase
    setup { sign_in create(:admin_user) }

    test "edits the site options" do
      visit edit_admin_options_path
      fill_in "site_ticket_personal_price", with: "1500"
      click_on "更新網站", match: :first
      # TODO: Improve check to ensure correct field is shown
      visit root_path

      assert_text "1500"
    end
  end
end
