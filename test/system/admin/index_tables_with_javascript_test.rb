# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # An index table keeps Chinese labels on one line instead of breaking them per glyph, and on a phone
  # sets each record as a block, so nothing is out of sight at the side.
  class IndexTablesWithJavascriptTest < JavaScriptSystemTestCase
    setup do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
      AdminUser.create!(email: "a-very-long-administrator-address@tgdf-example.org", deactivated_at: Time.current)
    end

    teardown do
      Capybara.app_host = "http://#{TEST_SITE_DOMAIN}"
      page.driver.browser.manage.window.resize_to(1400, 1400)
    end

    test "keeps headers and actions on one line at a laptop width" do
      page.driver.browser.manage.window.resize_to(1024, 800)
      visit admin_users_path

      assert_equal [ 1 ], line_counts("th").uniq
      assert_equal [ 1 ], line_counts("td a span, td button span").uniq
    end

    test "lines the first action up with its column header" do
      visit admin_users_path

      offset = page.evaluate_script(<<~JS)
        (() => {
          const header = document.createRange();
          header.selectNodeContents([...document.querySelectorAll("th")].pop());
          return document.querySelector("td svg[data-icon=square-pen]").getBoundingClientRect().left - header.getBoundingClientRect().left;
        })()
      JS

      assert_in_delta 0, offset, 1
    end

    test "sets each row as a block with its columns named on a phone" do
      resize_to_phone
      visit admin_users_path

      assert_no_selector "thead"
      assert_selector "tbody tr td span", text: AdminUser.human_attribute_name(:super_admin)
      assert_equal 0, evaluate_script("(() => { const frame = document.querySelector('table').parentElement; return frame.scrollWidth - frame.clientWidth; })()")
    ensure
      page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    end

    private

    def resize_to_phone
      page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 390, height: 800, deviceScaleFactor: 1, mobile: false)
    end

    def line_counts(selector)
      page.evaluate_script(<<~JS)
        [...document.querySelectorAll(#{selector.to_json})].map(e => {
          const range = document.createRange();
          range.selectNodeContents(e);
          return new Set([...range.getClientRects()].map(r => Math.round(r.top))).size;
        })
      JS
    end
  end
end
