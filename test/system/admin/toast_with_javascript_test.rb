# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class ToastWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_as_admin }

    teardown { Capybara.app_host = "http://#{TEST_SITE_DOMAIN}" }

    # A refusal stays until it is read: tenant pages on a host no site owns send the admin home.
    test "shows a refusal with its status icon until it is dismissed" do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
      visit admin_tags_path

      within("ui-toast-region[aria-label='通知']") do
        assert_css "ui-toast[data-type=error]", text: "請先選擇年度網站再操作"
        assert_css "ui-toast svg[data-icon=circle-x]"
        assert_no_css "ui-toast svg[data-icon=circle-check]"
        find("button[aria-label='關閉訊息']").click
      end

      assert_no_css "ui-toast"
    end

    test "leaves the toasts of one page behind on the next" do
      Capybara.app_host = "http://admin.example.localhost"
      sign_in admin_users(:admin)
      visit admin_tags_path
      assert_css "ui-toast", text: "請先選擇年度網站再操作"

      click_on "總覽"

      assert_no_css "ui-toast"
    end
  end
end
