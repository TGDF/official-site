# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SponsorLevelsTest < ApplicationSystemTestCase
    include System::Admin::SponsorData

    setup { sign_in_through_form }

    test "lists the sponsor levels" do
      create_sponsor_levels "白金級", "鑽石級"

      visit_admin "夥伴等級", group: "合作夥伴"

      assert_css "tr td", text: "白金級"
    end

    test "adds a sponsor level" do
      visit_admin "新增等級", group: "合作夥伴"
      fill_in_form :sponsor_level, name: "白金級"
      submit_with "新增夥伴等級"

      assert_css "tr td", text: "白金級"
    end

    test "edits a sponsor level" do
      create_sponsor_levels "白金級", "黃金級"

      visit_admin "夥伴等級", group: "合作夥伴"
      edit_row "白金級", :sponsor_level, name: "鑽石級", submit: "更新夥伴等級"

      assert_css "tr td", text: "鑽石級"
      assert_css "tr td", text: "黃金級"
    end

    test "deletes a sponsor level" do
      create_sponsor_levels "白金級"

      visit_admin "夥伴等級", group: "合作夥伴"
      click_on_row "白金級", "刪除"

      assert_no_css "tr td", text: "白金級"
    end
  end
end
