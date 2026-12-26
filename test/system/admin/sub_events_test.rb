# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SubEventsTest < ApplicationSystemTestCase
    setup { sign_in_as_admin }

    test "adds an event the home page then announces" do
      visit_admin "新增", group: "活動資訊"
      fill_in_form :sub_event, name: "實體論壇", starts_on: "2025-07-09", ends_on: "2025-07-10", location: "TICC"
      submit_with "新增活動資訊"

      assert_css "tr td", text: "7/9 – 7/10"

      visit "/"

      assert_css "dl dt", text: "實體論壇"
      assert_css "dl dd", text: "TICC"
    end

    test "edits an event" do
      SubEvent.create!(name: "實體論壇")

      visit_admin "列表", group: "活動資訊"
      click_on_row "實體論壇", "編輯"
      fill_in_form :sub_event, name: "線上直播"
      submit_with "更新活動資訊"

      assert_css "tr td", text: "線上直播"
    end

    test "deletes an event" do
      SubEvent.create!(name: "實體論壇")

      visit_admin "列表", group: "活動資訊"
      click_on_row "實體論壇", "刪除"

      assert_no_css "tr td", text: "實體論壇"
    end

    test "says why an event was not saved" do
      visit_admin "新增", group: "活動資訊"
      fill_in_form :sub_event, name: "實體論壇", starts_on: "2025-07-10", ends_on: "2025-07-09"
      submit_with "新增活動資訊"

      assert_text "結束日期不能早於開始日期"
    end
  end
end
