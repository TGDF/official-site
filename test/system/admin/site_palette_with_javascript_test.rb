# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class SitePaletteWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_as_admin }

    test "applies a preset to every colour and shows the saved colours on the front" do
      visit edit_admin_options_path
      set_color "site_theme_secondary", "#123456"
      click_on "套用預設配色"
      click_on "更新網站", match: :first

      assert_current_path edit_admin_options_path
      assert_equal "#1e2939", color("site_theme_secondary")
      assert_equal "#e7000b", color("site_theme_brand_hover")
      visit root_path
      assert_selector "body[style*='--theme-secondary: #1e2939'][style*='--theme-on-brand: #ffffff']"
    end

    test "suggests both hover colours from the brand colour when asked, never while it is picked" do
      visit edit_admin_options_path
      set_color "site_theme_brand", "#3b82f6"

      assert_equal "#e7000b", color("site_theme_brand_hover")
      click_on "依品牌色建議滑過色"
      assert_equal "#286fe1", color("site_theme_brand_hover")
      assert_equal "#0d58c8", color("site_theme_link_hover")
    end

    private

    def set_color(id, value)
      find_field(id).set(value).send_keys(:tab)
    end

    def color(id)
      find_field(id).value
    end
  end
end
