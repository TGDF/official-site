# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class SliderUploadsWithJavaScriptTest < JavaScriptSystemTestCase
    setup do
      sign_in admin_users(:admin)
      @slider = Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home")
    end

    test "keeps the image attached when removing a required image" do
      remove_image

      assert @slider.reload.image.attached?
    end

    test "tells the admin the image cannot be blank when removing a required image" do
      remove_image

      assert_text I18n.t("errors.messages.blank")
    end

    test "keeps the image attached when editing without choosing a file" do
      switch_language_to_english

      assert @slider.reload.image.attached?
    end

    test "saves the edit when editing without choosing a file" do
      switch_language_to_english

      assert_equal "en", @slider.reload.language
    end

    private

    def remove_image
      visit edit_admin_slider_path(@slider)
      check_in_form :slider, :remove_image
      submit_with "更新輪播"
    end

    def switch_language_to_english
      visit edit_admin_slider_path(@slider)
      select_option "English", from: "slider_language"
      submit_with "更新輪播"
    end
  end
end
