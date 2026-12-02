# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class PlansWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    test "adds a plan" do
      visit_admin "新增", group: "方案"
      fill_in_form :plan, name: "學生票", content: "測試內容", button_label: "立即購票", button_target: "https://tgdf.tw/", order: "1"
      submit_with "新增方案"

      assert_css "tr td", text: "學生票"
    end
  end
end
