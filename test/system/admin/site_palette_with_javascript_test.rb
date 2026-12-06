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
      assert_equal "oklch(0.278 0.033 256.85)", color("site_theme_secondary")
      assert_equal "oklch(0.577 0.245 27.32)", color("site_theme_brand_hover")
      visit root_path
      assert_selector "body[style*='--theme-secondary: oklch(0.278 0.033 256.85)'][style*='--theme-on-brand: oklch(1 0 none)']"
    end

    test "suggests both hover colours from the brand colour picked" do
      visit edit_admin_options_path
      set_color "site_theme_brand", "oklch(0.6 0.1 250)"

      assert_equal "oklch(0.54 0.1 250)", color("site_theme_brand_hover")
      assert_equal "oklch(0.468 0.1 250)", color("site_theme_link_hover")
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
