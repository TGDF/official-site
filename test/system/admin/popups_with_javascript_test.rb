# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class PopupsWithJavaScriptTest < JavaScriptSystemTestCase
    setup do
      sign_in_as_admin
      visit edit_admin_options_path
    end

    test "opens a menu the server rendered closed" do
      assert_no_selector "ui-menu-content"
      find("ui-menu-trigger > button", match: :first).click

      assert_selector "ui-menu-content", count: 1
    end

    test "opens a select's choices the server rendered closed" do
      visit edit_admin_ticket_options_path
      assert_no_selector "ui-select-content"
      find_button(id: "site_streaming_enabled").click

      assert_selector "ui-select-content ui-select-item", text: "是"
    end

    test "opens a colour picker's popup the server rendered closed" do
      assert_no_selector "ui-popover-content"
      find("ui-popover-trigger > button", match: :first).click

      assert_selector "ui-popover-content ui-color-picker-area"
    end
  end
end
