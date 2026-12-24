# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class SidebarWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_as_admin }

    test "skips the items of a closed group when tabbing" do
      find("nav[aria-label='側邊選單'] a", text: "總覽").send_keys(:tab)

      assert_equal "news-submenu", evaluate_script("document.activeElement.getAttribute('aria-controls')")
      send_keys :tab
      assert_equal "slider-submenu", evaluate_script("document.activeElement.getAttribute('aria-controls')")
    end

    # The agenda editor refreshes by morphing the page, which keeps what ui-sdk parts wrote.
    test "keeps a group the admin opened through a morph refresh" do
      visit admin_agenda_path
      find("nav[aria-label='側邊選單'] button", text: "新聞").click
      assert_css "#news-submenu a", text: "列表"

      click_on "編輯此日"
      within("[role=dialog][data-open]") do
        fill_in "顯示名稱", with: "第一天"
        click_on "更新日期"
      end

      assert_css "[role=tab]", text: "第一天"
      assert_css "#news-submenu a", text: "列表"
      assert_css "nav[aria-label='側邊選單'] button[aria-expanded=true][aria-controls=news-submenu]", text: "新聞"
    end

    test "opens the sidebar from its toggle on a narrow screen" do
      page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 390, height: 800, deviceScaleFactor: 1, mobile: false)
      visit admin_root_path

      assert_equal 0, evaluate_script("document.querySelector('header').getBoundingClientRect().top"), "the toggle rests on the top bar"
      assert_no_selector "nav[aria-label='側邊選單']"
      find("button[aria-label='選單']").click
      assert_selector "nav[aria-label='側邊選單'] a", text: "總覽"
      find("button[aria-label='選單']").click
      assert_no_selector "nav[aria-label='側邊選單']"
    ensure
      page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    end
  end
end
