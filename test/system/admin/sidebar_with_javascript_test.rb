# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class SidebarWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    test "skips the items of a closed group when tabbing" do
      find("nav[aria-label=Sidebar] a", text: "總覽").send_keys(:tab)

      assert_equal "news-submenu", evaluate_script("document.activeElement.getAttribute('aria-controls')")
      send_keys :tab
      assert_equal "slider-submenu", evaluate_script("document.activeElement.getAttribute('aria-controls')")
    end

    test "opens the sidebar from its toggle on a narrow screen" do
      page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 390, height: 800, deviceScaleFactor: 1, mobile: false)
      visit admin_root_path

      assert_no_selector "nav[aria-label=Sidebar]"
      find("button[aria-label='選單']").click
      assert_selector "nav[aria-label=Sidebar] a", text: "總覽"
    ensure
      page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    end
  end
end
