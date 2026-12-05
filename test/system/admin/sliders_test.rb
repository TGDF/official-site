# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SlidersTest < ApplicationSystemTestCase
    setup { sign_in_as_admin }

    test "lists the sliders" do
      5.times { create_home_slide "zh-TW" }

      visit_admin "列表", group: "輪播"

      assert_css "tr td", text: "繁體中文"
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
  end
end
