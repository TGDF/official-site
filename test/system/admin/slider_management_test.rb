# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SliderManagementTest < ApplicationSystemTestCase
    include System::Admin::SliderData

    setup { sign_in_through_form }

    test "lists a slider" do
      create_home_slide "zh-TW"

      visit_admin "列表", group: "輪播"

      assert_css "tr td", text: "繁體中文"
    end

    test "adds a new slider" do
      visit_admin "新增", group: "輪播"
      attach_in_form :slider, image: "TGDF.png"
      select_in_form :slider, language: "繁體中文", page: "首頁"
      submit_with "新增輪播"

      assert_css "tr td", text: "繁體中文"
    end

    test "edits a slider's language" do
      create_home_slide "zh-TW"

      visit_admin "列表", group: "輪播"
      click_on "編輯"
      select_in_form :slider, language: "English", page: "首頁"
      submit_with "更新輪播"

      assert_css "tr td", text: "English"
    end

    test "deletes a slider from the list" do
      create_home_slide "zh-TW"
      create_home_slide "en"

      visit_admin "列表", group: "輪播"
      click_on_row "繁體中文", "刪除"

      assert_no_css "tr td", text: "繁體中文"
    end
  end
end
