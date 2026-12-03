# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SlidersTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists the sliders" do
      5.times { create_home_slide "zh-TW" }

      visit_admin "列表", group: "輪播"

      assert_css "tr td", text: "繁體中文"
    end

    test "adds a slider" do
      visit_admin "新增", group: "輪播"
      attach_in_form :slider, image: "TGDF.png"
      select_in_form :slider, language: "繁體中文", page: "首頁"
      submit_with "新增輪播"

      assert_css "tr td", text: "繁體中文"
    end

    test "edits a slider" do
      open_home_slide_form
      select_in_form :slider, language: "English", page: "首頁"
      submit_with "更新輪播"

      assert_css "tr td", text: "English"
    end

    test "cannot remove the image a slider requires" do
      open_home_slide_form
      check_in_form :slider, :remove_image
      submit_with "更新輪播"

      assert_text "有1個錯誤發生使得「輪播」無法被儲存。"
      assert_text "圖片不能為空白"
      assert Slider.find_by!(language: "zh-TW").image.attached?
    end

    test "deletes a slider" do
      create_home_slide "zh-TW"
      create_home_slide "en"

      visit_admin "列表", group: "輪播"
      click_on_row "繁體中文", "刪除"

      assert_no_css "tr td", text: "繁體中文"
    end

    private

    def create_home_slide(language)
      Slider.create!(image: fixture_file_upload("TGDF.png"), language:, interval: "5000", page: "home")
    end

    def open_home_slide_form
      create_home_slide "zh-TW"
      visit_admin "列表", group: "輪播"
      click_on_row "繁體中文", "編輯"
    end
  end
end
