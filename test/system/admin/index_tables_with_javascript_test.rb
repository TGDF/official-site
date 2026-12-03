# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  # An index table keeps Chinese labels on one line and scrolls inside its card when the screen is
  # narrower than the table, instead of breaking labels per glyph or being clipped by the card.
  class IndexTablesWithJavascriptTest < JavaScriptSystemTestCase
    setup do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
      AdminUser.create!(email: "a-very-long-administrator-address@tgdf-example.org", password: "Passw0rd$", deactivated_at: Time.current)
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
          return document.querySelector("td i.fa-edit").getBoundingClientRect().left - header.getBoundingClientRect().left;
        })()
      JS

      assert_in_delta 0, offset, 1
    end

    test "scrolls a table wider than its card instead of clipping it" do
      page.driver.browser.manage.window.resize_to(390, 800)
      visit admin_users_path

      clipped = page.evaluate_script(<<~JS)
        [...document.querySelectorAll("main *")].filter(e => getComputedStyle(e).overflowX === "hidden" && e.scrollWidth > e.clientWidth).length
      JS
      scrolls = page.evaluate_script(<<~JS)
        (() => { const frame = document.querySelector("table").parentElement; return frame.scrollWidth > frame.clientWidth && getComputedStyle(frame).overflowX === "auto"; })()
      JS

      assert_equal 0, clipped
      assert scrolls
    end

    private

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
