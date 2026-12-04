# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AgendaManagementWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    test "creates an agenda item" do
      visit_admin "新增", group: "議程"
      fill_in_form :session, subject: "The Game and AI in 2024", description: "Discuss the game and AI in 2024"
      submit_with "新增議程"

      assert_css "tr td", text: "The Game and AI in 2024"
    end

    test "edits an agenda item" do
      Session.create!(subject: "The Game and AI in 2024", description: "Discuss the game and AI in 2024")

      visit_admin "列表", group: "議程"
      edit_row "The Game and AI in 2024", :session, subject: "The Game and AI in 2025", description: "Discuss the game and AI in 2025", submit: "更新議程"

      assert_css "tr td", text: "The Game and AI in 2025"
    end
  end
end
