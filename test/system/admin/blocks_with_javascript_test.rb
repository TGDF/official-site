# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class BlocksWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    test "adds a text block" do
      fill_in_new_block "Hello World"
      select_in_form :block, language: "繁體中文", page: "遊戲夜市", component_type: "文字"
      submit_with "新增區塊"

      assert_css "tr td", text: "Hello World"
    end

    test "edits a block" do
      Block.create!(content: "Section 1", language: "zh-TW", component_type: "text", page: "night_market")

      visit admin_root_path
      click_admin_sidebar "列表", group: "區塊"
      click_on "編輯"
      fill_in_form :block, content: "Night Market is Ready"
      submit_with "更新區塊"

      assert_css "tr td", text: "Night Market is Ready"
    end

    test "adds a Twitch live block" do
      fill_in_new_block "Hello World"
      select_in_form :block, component_type: "Twitch 直播"
      submit_with "新增區塊"

      assert_css "tr td", text: "Hello World"
    end

    private

    def fill_in_new_block(content)
      visit admin_root_path
      click_admin_sidebar "新增", group: "區塊"
      fill_in_form :block, content:, order: "1"
    end
  end
end
