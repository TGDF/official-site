# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class RoomsTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists all rooms" do
      (1..5).each { |order| Room.create!(name: "Room #{order}", order:) }

      visit_admin "場地", group: "議程"

      (1..5).each { |order| assert_css "tr td", text: "Room #{order}" }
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

    private

    def create_rooms
      Room.create!(name: "R101", order: 1)
      Room.create!(name: "R102", order: 2)
    end
  end
end
