# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AdminSlotsTest < ApplicationSystemTestCase
    setup do
      sign_in admin_users(:admin)
      Flipper.enable(SlotSchedule::FLAG)
      @first, @second, @third = [ 1, 2, 3 ].map { |order| Room.create!(name: "R#{order}", order:) }
    end

    test "opens the agenda from the sidebar once the flag is on" do
      visit_admin "議程表", group: "議程"

      assert_current_path admin_slots_path
    end

    test "keeps the time rows in the sidebar while the flag is off" do
      Flipper.disable(SlotSchedule::FLAG)
      visit admin_root_path

      within('nav[aria-label="側邊選單"]') do
        assert_link "時段", href: admin_agenda_times_path, visible: :all
        assert_no_link "議程表", visible: :all
      end
    end

    test "shows the agenda with each slot linked to its form" do
      slot = place("10:00", "11:00", @first)

      visit admin_slots_path
      click_on "Day 1 - 10:00 ~ 11:00"

      assert_current_path edit_admin_slot_path(slot)
    end

    test "adds a break over two rooms" do
      visit new_admin_slot_path
      fill_in_form :slot, starts_at: "12:00", ends_at: "13:30", title: "午休"
      check "R1"
      check "R2"
      submit_with "新增時段"

      slot = Slot.last
      assert_equal [ "午休", [ @first.id, @second.id ] ], [ slot.title, slot.room_ids.sort ]
      assert_current_path admin_slots_path
    end

    test "places a session it offers among the unscheduled ones" do
      place("09:00", "10:00", @third, session_id: Session.create!(subject: "已排入", description: "-").id)

      visit new_admin_slot_path
      fill_in_form :slot, starts_at: "10:00", ends_at: "11:00"
      check "R1"

      assert_no_select "slot_session_id", with_options: [ "已排入" ]
      select "開幕演講", from: "slot_session_id"
      submit_with "新增時段"

      assert_equal Slot.last, sessions(:keynote).reload.slot
    end

    test "names the slot a room is already taken by" do
      place("10:00", "11:00", @first, title: "午休")

      visit new_admin_slot_path
      fill_in_form :slot, starts_at: "10:30", ends_at: "11:30"
      check "R1"
      submit_with "新增時段"

      assert_text "衝突：R1 在 7/16 10:00–11:00 已經安排了「午休」"
    end

    test "refuses rooms that are not side by side" do
      visit new_admin_slot_path
      fill_in_form :slot, starts_at: "10:00", ends_at: "11:00"
      check "R1"
      check "R3"
      submit_with "新增時段"

      assert_text "場地必須是相鄰的場地"
    end

    test "moves a slot to another time" do
      slot = place("10:00", "11:00", @first)

      visit edit_admin_slot_path(slot)
      fill_in_form :slot, starts_at: "14:00", ends_at: "15:00"
      submit_with "更新時段"

      assert_equal "14:00", slot.reload.starts_at.strftime("%H:%M")
    end

    test "deletes a slot, leaving its session unscheduled" do
      slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)

      visit edit_admin_slot_path(slot)
      click_on "刪除"

      assert_equal 0, Slot.count
      assert_nil sessions(:keynote).reload.slot_id
    end

    private

    def place(starts_at, ends_at, *rooms, **attributes)
      Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
    end
  end
end
