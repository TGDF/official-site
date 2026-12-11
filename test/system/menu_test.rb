# frozen_string_literal: true

require "application_system_test_case"

class MenuTest < ApplicationSystemTestCase
  test "shows the menu" do
    visit "/"

    within_main_menu do
      assert_text "首頁"
      assert_text "新聞"
      assert_text "議程表"
      assert_text "合作夥伴"
      assert_text "活動守則"
    end
  end

  test "hides the menu when CFP mode is enabled" do
    sites(:main).update!(cfp_only_mode: true)

    visit "/"

    within_main_menu do
      assert_text "活動守則"
      assert_no_text "首頁"
      assert_no_text "新聞"
      assert_no_text "議程表"
      assert_no_text "合作夥伴"
    end
  end

  test "shows only the visible items of a customized secondary menu, in their order" do
    MenuItem.create!(name: "立即購票", link: "https://example.com", visible: true, menu_id: "secondary", position: 2)
    MenuItem.create!(name: "會後問卷", link: "https://example.com", visible: false, menu_id: "secondary", position: 1)
    MenuItem.create!(name: "大會手冊", link: "https://example.com", visible: true, menu_id: "secondary", position: 0)

    visit "/"

    within_main_menu do
      assert_text(/大會手冊.*立即購票/m)
      assert_no_text "會後問卷"
    end
  end
end
