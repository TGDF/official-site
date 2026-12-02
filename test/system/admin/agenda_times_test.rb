# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AgendaTimesTest < ApplicationSystemTestCase
    setup do
      sign_in_through_form
      @day = AgendaDay.create!(label: "Day1", date: "2024-07-10")
    end

    test "lists all agenda times" do
      (1..5).each { |order| AgendaTime.create!(label: "Time #{order}", day: @day, order:) }

      visit_admin "時段", group: "議程"

      (1..5).each { |order| assert_css "tr td", text: "Time #{order}" }
    end

    test "creates an agenda time" do
      visit_admin "新增時段", group: "議程"
      fill_in_form :agenda_time, label: "Example Time"
      select_in_form :agenda_time, day_id: "Day1 (2024-07-10)"
      submit_with "新增時段"

      assert_css "tr td", text: "Example Time"
      assert_css "tr td", text: "Day1"
    end

    test "edits an agenda time" do
      AgendaTime.create!(label: "Old Label", day: @day, order: 1)

      visit_admin "時段", group: "議程"
      click_on_row "Old Label", "編輯"
      fill_in_form :agenda_time, label: "New agenda_time Label"
      select_in_form :agenda_time, day_id: "Day1 (2024-07-10)"
      submit_with "更新時段"

      assert_css "tr td", text: "New agenda_time Label"
      assert_css "tr td", text: "Day1"
    end

    test "destroys an agenda time" do
      AgendaTime.create!(label: "To be gone", day: @day, order: 1)

      visit_admin "時段", group: "議程"
      click_on_row "To be gone", "刪除"

      assert_no_css "tr td", text: "To be gone"
    end
  end
end
