# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class SponsorsTest < ApplicationSystemTestCase
    include System::Admin::SponsorData

    setup { sign_in_through_form }

    test "lists the sponsors" do
      create_sponsor_levels "白金級"
      create_sponsor "Sponsor 1", level: "白金級"
      create_sponsor "Sponsor 2", level: "白金級"
      create_sponsor "Sponsor 3", level: "白金級"

      visit_admin "列表", group: "合作夥伴"

      assert_css "tr td", text: "Sponsor 1"
      assert_css "tr td", text: "Sponsor 2"
      assert_css "tr td", text: "Sponsor 3"
    end

    test "adds a sponsor" do
      create_sponsor_levels "白金級"

      visit_admin "新增", group: "合作夥伴"
      fill_in_form :sponsor, name: "Example"
      select_in_form :sponsor, level_id: "白金級"
      attach_in_form :sponsor, logo: "TGDF.png"
      submit_with "新增合作夥伴"

      assert_css "tr td", text: "Example"
    end

    test "edits a sponsor" do
      create_sponsor_levels "白金級", "黃金級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      edit_row "雷亞遊戲", :sponsor, name: "New sponsor Name", submit: "更新合作夥伴"

      assert_css "tr td", text: "New sponsor Name"
    end

    test "cannot remove the logo a sponsor requires" do
      create_sponsor_levels "白金級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      click_on_row "雷亞遊戲", "編輯"
      check_in_form :sponsor, :remove_logo
      submit_with "更新合作夥伴"

      assert_text "有1個錯誤發生使得「合作夥伴」無法被儲存。"
      assert_text "Logo不能為空白"
      assert Sponsor.i18n.find_by!(name: "雷亞遊戲").logo.attached?
    end

    test "deletes a sponsor" do
      create_sponsor_levels "白金級"
      create_sponsor "雷亞遊戲", level: "白金級"

      visit_admin "列表", group: "合作夥伴"
      click_on_row "雷亞遊戲", "刪除"

      assert_no_css "tr td", text: "雷亞遊戲"
    end
  end
end
