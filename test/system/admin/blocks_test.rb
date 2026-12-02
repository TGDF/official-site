# frozen_string_literal: true

require "application_system_test_case"

module Admin
  class BlocksTest < ApplicationSystemTestCase
    setup { sign_in_through_form }

    test "lists the blocks" do
      create_text_block "Section 1"
      create_text_block "Section 2"

      visit admin_root_path
      click_admin_sidebar "列表", group: "區塊"

      assert_css "tr td", text: "Section 1"
      assert_css "tr td", text: "Section 2"
    end

    test "deletes a block" do
      create_text_block "Section 1"

      visit admin_root_path
      click_admin_sidebar "列表", group: "區塊"
      click_on_row "Section 1", "刪除"

      assert_no_css "tr td", text: "Section 1"
    end

    private

    def create_text_block(content)
      Block.create!(content:, language: "zh-TW", component_type: "text", page: "night_market")
    end
  end
end
