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
      assert_equal "#ffc340", color("site_theme_secondary")
      visit root_path
      assert_selector "body[style*='--theme-secondary: #ffc340'][style*='--theme-on-brand: #ffffff']"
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
