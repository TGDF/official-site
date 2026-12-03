# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class MenuItemsTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists the menu items" do
      create_secondary_menu_item "立即購票", visible: true
      create_secondary_menu_item "會後問卷", visible: false

      visit_admin "列表", group: "選單"

      assert_css "tr td", text: "立即購票"
      assert_css "tr td", text: "會後問卷"
    end

    test "creates a menu item" do
      visit_admin "新增", group: "選單"
      fill_in_form :menu_item, name: "立即購票", link: "https://example.com"
      submit_with "新增選單項目"

      assert_css "tr td", text: "立即購票"
    end

    test "edits a menu item" do
      create_secondary_menu_item "立即購票", visible: true

      visit_admin "列表", group: "選單"
      click_on_row "立即購票", "編輯"
      fill_in_form :menu_item, name: "會後問卷", link: "https://example.com"
      submit_with "更新選單項目"

      assert_css "tr td", text: "會後問卷"
    end

    test "deletes a menu item" do
      create_secondary_menu_item "立即購票", visible: true

      visit_admin "列表", group: "選單"
      click_on_row "立即購票", "刪除"

      assert_no_css "tr td", text: "立即購票"
    end

    private

    def create_secondary_menu_item(name, visible:)
      MenuItem.create!(name:, link: "https://example.com", visible:, menu_id: "secondary")
    end
  end
end
