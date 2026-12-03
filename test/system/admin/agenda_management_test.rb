# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AgendaManagementTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists the agenda tags" do
      AgendaTag.create!(name: "Programming")

      visit_admin "標籤", group: "議程"

      assert_css "tr td", text: "Programming"
    end

    test "creates an agenda tag" do
      visit_admin "新增標籤", group: "議程"
      fill_in_form :agenda_tag, name: "Music"
      submit_with "新增標籤"

      assert_css "tr td", text: "Music"
    end

    test "edits an agenda tag" do
      AgendaTag.create!(name: "Programming")

      visit_admin "標籤", group: "議程"
      click_on_row "Programming", "編輯"
      fill_in_form :agenda_tag, name: "Music"
      submit_with "更新標籤"

      assert_css "tr td", text: "Music"
    end

    test "deletes an agenda tag" do
      AgendaTag.create!(name: "Programming")

      visit_admin "標籤", group: "議程"
      click_on_row "Programming", "刪除"

      assert_no_css "tr td", text: "Programming"
    end

    test "lists the agenda rooms" do
      create_rooms

      visit_admin "場地", group: "議程"

      assert_css "tr td", text: "Room 1"
      assert_css "tr td", text: "Room 2"
    end

    test "creates an agenda room" do
      visit_admin "新增場地", group: "議程"
      fill_in_form :room, name: "Room 3", order: "3"
      submit_with "新增場地"

      assert_css "tr td", text: "Room 3"
    end

    test "edits an agenda room" do
      create_rooms

      visit_admin "場地", group: "議程"
      edit_row "Room 1", :room, name: "Room 3", order: "3", submit: "更新場地"

      assert_css "tr td", text: "Room 3"
    end

    test "deletes an agenda room" do
      create_rooms

      visit_admin "場地", group: "議程"
      click_on_row "Room 1", "刪除"

      assert_no_css "tr td", text: "Room 1"
    end

    test "lists the agenda days" do
      create_days

      visit_admin "日期", group: "議程"

      assert_css "tr td", text: "Day1"
      assert_css "tr td", text: "Day2"
      assert_css "tr td", text: "2024-07-10"
      assert_css "tr td", text: "2024-07-11"
    end

    test "creates an agenda day" do
      visit_admin "新增日期", group: "議程"
      fill_in_form :agenda_day, label: "Day1", date: "2024-07-10"
      submit_with "新增日期"

      assert_css "tr td", text: "Day1"
      assert_css "tr td", text: "2024-07-10"
    end

    test "edits an agenda day" do
      create_days

      visit_admin "日期", group: "議程"
      edit_row "Day1", :agenda_day, label: "Day3", date: "2024-07-12", submit: "更新日期"

      assert_css "tr td", text: "Day3"
      assert_css "tr td", text: "2024-07-12"
    end

    test "deletes an agenda day" do
      create_days

      visit_admin "日期", group: "議程"
      click_on_row "Day1", "刪除"

      assert_no_css "tr td", text: "Day1"
      assert_no_css "tr td", text: "2024-07-10"
    end

    test "lists the agenda times" do
      create_times

      visit_admin "時段", group: "議程"

      assert_css "tr td", text: "08:00-09:00"
      assert_css "tr td", text: "09:00-10:00"
      assert_css "tr td", text: "Day1"
    end

    test "creates an agenda time" do
      create_day1

      visit_admin "新增時段", group: "議程"
      fill_in_form :agenda_time, label: "08:00-09:00"
      select_in_form :agenda_time, day_id: "Day1 (2024-07-10)"
      submit_with "新增時段"

      assert_css "tr td", text: "08:00-09:00"
      assert_css "tr td", text: "Day1"
    end

    test "edits an agenda time" do
      create_times

      visit_admin "時段", group: "議程"
      click_on_row "08:00-09:00", "編輯"
      fill_in_form :agenda_time, label: "10:00-11:00"
      select_in_form :agenda_time, day_id: "Day1 (2024-07-10)"
      submit_with "更新時段"

      assert_css "tr td", text: "10:00-11:00"
      assert_css "tr td", text: "Day1"
    end

    test "deletes an agenda time" do
      create_times

      visit_admin "時段", group: "議程"
      click_on_row "08:00-09:00", "刪除"

      assert_no_css "tr td", text: "08:00-09:00"
    end

    test "lists the agenda items" do
      create_agenda

      visit_admin "列表", group: "議程"

      assert_css "tr td", text: "The Game and AI in 2024"
    end

    test "deletes an agenda item" do
      create_agenda

      visit_admin "列表", group: "議程"
      click_on_row "The Game and AI in 2024", "刪除"

      assert_no_css "tr td", text: "The Game and AI in 2024"
    end

    private

    def create_rooms
      Room.create!(name: "Room 1", order: 1)
      Room.create!(name: "Room 2", order: 2)
    end

    def create_day1
      AgendaDay.create!(label: "Day1", date: "2024-07-10")
    end

    def create_days
      create_day1
      AgendaDay.create!(label: "Day2", date: "2024-07-11")
    end

    def create_times
      day = create_day1
      AgendaTime.create!(label: "08:00-09:00", day:, order: 1)
      AgendaTime.create!(label: "09:00-10:00", day:, order: 2)
    end

    def create_agenda
      Agenda.create!(subject: "The Game and AI in 2024", description: "Discuss the game and AI in 2024")
    end
  end
end
