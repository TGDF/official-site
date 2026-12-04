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

    test "keeps a room a slot occupies, naming the slot" do
      room = Room.create!(name: "R101", order: 1)
      Slot.create!(day: days(:day_one), starts_at: "12:00", ends_at: "13:00", room_ids: [ room.id ], title: "午休")

      visit admin_rooms_path
      click_on_row "R101", "刪除"

      assert_text "時段仍佔用這個場地：午休，請先移開"
      assert_css "tr td", text: "R101"
    end

    private

    def create_rooms
      Room.create!(name: "R101", order: 1)
      Room.create!(name: "R102", order: 2)
    end
  end
end
