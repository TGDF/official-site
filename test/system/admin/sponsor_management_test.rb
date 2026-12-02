# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SponsorManagementTest < ApplicationSystemTestCase
    include System::Admin::SponsorData

    setup { sign_in_through_form }

    test "lists the sponsor levels among sponsors" do
      create_sponsor_levels "白金級", "鑽石級"

      visit_admin "夥伴等級", group: "合作夥伴"

      assert_css "tr td", text: "白金級"
    end

    test "lists a sponsor" do
      create_sponsor_levels "白金級", "鑽石級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"

      assert_css "tr td", text: "雷亞遊戲"
    end

    test "adds a new sponsor level" do
      visit_admin "新增等級", group: "合作夥伴"
      fill_in_form :sponsor_level, name: "白金級"
      submit_with "新增夥伴等級"

      assert_css "tr td", text: "白金級"
    end

    test "renames a sponsor level" do
      create_sponsor_levels "白金級", "黃金級"

      visit_admin "夥伴等級", group: "合作夥伴"
      edit_row "白金級", :sponsor_level, name: "鑽石級", submit: "更新夥伴等級"

      assert_css "tr td", text: "鑽石級"
      assert_css "tr td", text: "黃金級"
    end

    test "deletes a sponsor level from the list" do
      create_sponsor_levels "白金級"

      visit_admin "夥伴等級", group: "合作夥伴"
      click_on_row "白金級", "刪除"

      assert_no_css "tr td", text: "白金級"
    end

    test "adds a new sponsor" do
      create_sponsor_levels "白金級"

      visit_admin "新增", group: "合作夥伴"
      fill_in_form :sponsor, name: "雷亞遊戲"
      select_in_form :sponsor, level_id: "白金級"
      attach_in_form :sponsor, logo: "TGDF.png"
      submit_with "新增合作夥伴"

      assert_css "tr td", text: "雷亞遊戲"
    end

    test "renames a sponsor" do
      create_sponsor_levels "白金級", "黃金級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      edit_row "雷亞遊戲", :sponsor, name: "台北遊戲開發者論壇", submit: "更新合作夥伴"

      assert_css "tr td", text: "台北遊戲開發者論壇"
    end

    test "deletes a sponsor from the list" do
      create_sponsor_levels "白金級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      click_on_row "雷亞遊戲", "刪除"

      assert_no_css "tr td", text: "雷亞遊戲"
    end
  end
end
