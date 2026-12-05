# frozen_string_literal: true

require "test_helper"

module Ui
  class DialogComponentTest < ViewComponent::TestCase
    test "is named by its title for assistive technology" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉")) { "表單" }

      title_id = page.find("h2", text: "編輯時段", visible: :all)[:id]
      assert_selector "dialog[aria-labelledby='#{title_id}']", text: "表單", visible: :all
    end

    test "closes through a button named for assistive technology" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉"))

      assert_selector "dialog button[type=button][aria-label='關閉'][data-action='dialog#close']", visible: :all
    end

    test "puts its actions beside the close button, in the order they are added" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉")) do |dialog|
        dialog.with_action { "複製" }
        dialog.with_action { "刪除" }
      end

      assert_selector "h2 + div", text: /複製\s*刪除/, visible: :all
      assert_selector "h2 + div button[aria-label='關閉']", visible: :all
    end

    test "leaves opening to its controller, which shows it as a modal" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉"))

      assert_selector "dialog[data-controller=dialog]:not([open])", visible: :all
    end
  end
end
