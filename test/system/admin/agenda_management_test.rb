# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class AgendaManagementTest < ApplicationSystemTestCase
    setup { sign_in_as_admin }

    test "lists the agenda tags" do
      Tag.create!(name: "Programming")

      visit_admin "標籤", group: "議程"

      assert_css "tr td", text: "Programming"
    end

    test "creates an agenda tag" do
      visit_admin "新增標籤", group: "議程"
      fill_in_form :tag, name: "Music"
      submit_with "新增標籤"

      assert_css "tr td", text: "Music"
    end

    test "edits an agenda tag" do
      Tag.create!(name: "Programming")

      visit_admin "標籤", group: "議程"
      click_on_row "Programming", "編輯"
      fill_in_form :tag, name: "Music"
      submit_with "更新標籤"

      assert_css "tr td", text: "Music"
    end

    test "deletes an agenda tag" do
      Tag.create!(name: "Programming")

      visit_admin "標籤", group: "議程"
      click_on_row "Programming", "刪除"

      assert_no_css "tr td", text: "Programming"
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

    def create_agenda
      Session.create!(subject: "The Game and AI in 2024", description: "Discuss the game and AI in 2024")
    end
  end
end
