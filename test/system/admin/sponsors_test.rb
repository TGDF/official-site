# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SponsorsTest < ApplicationSystemTestCase
    include System::Admin::SponsorData

    setup { sign_in_as_admin }

    test "lists the sponsors" do
      create_sponsor "Sponsor 1", level: "白金級"
      create_sponsor "Sponsor 2", level: "白金級"
      create_sponsor "Sponsor 3", level: "白金級"

      visit_admin "列表", group: "合作夥伴"

      assert_css "tr td", text: "Sponsor 1"
      assert_css "tr td", text: "Sponsor 2"
      assert_css "tr td", text: "Sponsor 3"
    end

    test "edits a sponsor" do
      create_sponsor_levels "白金級", "黃金級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      edit_row "雷亞遊戲", :sponsor, name: "New sponsor Name", submit: "更新合作夥伴"

      assert_css "tr td", text: "New sponsor Name"
    end

    test "deletes a sponsor" do
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      click_on_row "雷亞遊戲", "刪除"

      assert_no_css "tr td", text: "雷亞遊戲"
    end
  end
end
