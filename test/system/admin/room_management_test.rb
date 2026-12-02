# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class RoomManagementTest < ApplicationSystemTestCase
    include System::Admin::RoomData

    setup { sign_in_through_form }

    test "lists the rooms" do
      create_rooms

      visit_admin "場地", group: "議程"

      assert_css "tr td", text: "R101"
      assert_css "tr td", text: "R102"
    end

    test "adds a room" do
      create_rooms

      visit_admin "新增場地", group: "議程"
      fill_in_form :room, name: "R103", order: "3"
      submit_with "新增場地"

      assert_css "tr td", text: "R101"
      assert_css "tr td", text: "R102"
      assert_css "tr td", text: "R103"
    end

    test "edits a room" do
      create_rooms

      visit_admin "場地", group: "議程"
      edit_row "R101", :room, name: "R103", order: "1", submit: "更新場地"

      assert_css "tr td", text: "R103"
      assert_css "tr td", text: "R102"
    end

    test "deletes a room" do
      create_rooms

      visit_admin "場地", group: "議程"
      click_on_row "R101", "刪除"

      assert_css "tr td", text: "R102"
    end
  end
end
