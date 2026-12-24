# frozen_string_literal: true

require "test_helper"

module Ui
  class DialogComponentTest < ViewComponent::TestCase
    test "names the dialog by its title part" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉")) { "表單" }

      assert_selector "ui-dialog ui-dialog-content ui-dialog-title h2", text: "編輯時段", visible: :all
      assert_selector "ui-dialog-content", text: "表單", visible: :all
    end

    test "closes through a close part holding a button named for assistive technology" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉"))

      assert_selector "ui-dialog-close button[type=button][aria-label='關閉']", visible: :all
    end

    test "puts its actions beside the close button, in the order they are added" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉")) do |dialog|
        dialog.with_action { "複製" }
        dialog.with_action { "刪除" }
      end

      assert_selector "ui-dialog-title + div", text: /複製\s*刪除/, visible: :all
      assert_selector "ui-dialog-title + div ui-dialog-close button[aria-label='關閉']", visible: :all
    end

    test "opens as it appears, over a scrim, and empties its frame once closed" do
      render_inline(DialogComponent.new(title: "編輯時段", close: "關閉"))

      assert_selector "ui-dialog[default-open][data-controller=dialog][data-action='openchangecomplete->dialog#discard']", visible: :all
      assert_selector "ui-dialog > ui-dialog-backdrop[hidden].bg-scrim + ui-dialog-content[hidden].bg-background.shadow-floating", visible: :all
    end
  end
end
