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

    test "crops the slides as the year's option does on the front" do
      slide = create_home_slide "zh-TW"

      assert_slide_crops slide, preview: 144, form: 170
      sites(:main).update!(slider_two_to_one: true)
      assert_slide_crops slide, preview: 128, form: 192
    end

    test "deletes a slider" do
      create_home_slide "zh-TW"
      create_home_slide "en"

      visit_admin "列表", group: "輪播"
      click_on_row "繁體中文", "刪除"

      assert_no_css "tr td", text: "繁體中文"
    end

    private

    def assert_slide_crops(slide, preview:, form:)
      visit admin_sliders_path
      assert_selector "tr img[width='#{preview}'][height='64']"
      visit edit_admin_slider_path(slide)
      assert_selector "form img[width='384'][height='#{form}']"
    end

    def create_home_slide(language)
      Slider.create!(image: fixture_file_upload("TGDF.png"), language:, interval: "5000", page: "home")
    end
  end
end
