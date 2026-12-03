# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SpeakerManagementTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists the speakers" do
      create_speaker(name: "John", slug: "john", title: "Sr. Game Engineer", order: 1)
      create_speaker(name: "Jane", slug: "jane", title: "Sr. Game Designer", order: 2)

      visit_admin "列表", group: "講者"

      assert_css "tr td", text: "John"
      assert_css "tr td", text: "Jane"
    end

    test "updates a speaker" do
      create_speaker(name: "Jane", slug: "john", title: "Sr. Game Engineer", order: 1)

      visit_admin "列表", group: "講者"
      click_on_row "Jane", "編輯"
      fill_in_form :speaker, name: "John"
      submit_with "更新講者"

      assert_css "tr td", text: "John"
    end

    test "deletes a speaker" do
      create_speaker(name: "Jane", slug: "john", title: "Sr. Game Engineer", order: 1)

      visit_admin "列表", group: "講者"
      click_on_row "Jane", "刪除"

      assert_no_css "tr td", text: "Jane"
    end

    private

    def create_speaker(**attributes)
      Speaker.create!(**attributes, description: "Awesome speaker", avatar: fixture_file_upload("TGDF.png"))
    end
  end
end
