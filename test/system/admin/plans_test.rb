# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class PlansTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists the plans" do
      create_plan "自訂票", order: "1"
      create_plan "學生票", order: "2"

      visit_admin "列表", group: "方案"

      assert_css "tr td", text: "自訂票"
      assert_css "tr td", text: "學生票"
    end

    test "edits a plan" do
      create_plan "自訂票"

      visit_admin "列表", group: "方案"
      click_on_row "自訂票", "編輯"
      fill_in_form :plan, name: "學生票"
      submit_with "更新方案"

      assert_css "tr td", text: "學生票"
    end

    test "deletes a plan" do
      create_plan "自訂票"

      visit_admin "列表", group: "方案"
      click_on_row "自訂票", "刪除"

      assert_no_css "tr td", text: "自訂票"
    end

    private

    def create_plan(name, **attributes)
      Plan.create!(name:, content: "<strong>強調顯示</strong>", button_label: "立即預留", **attributes)
    end
  end
end
