# frozen_string_literal: true

require "test_helper"

module Ui
  class AlertDialogComponentTest < ViewComponent::TestCase
    test "asks with its message as the title part, which names the dialog" do
      render_inline(AlertDialogComponent.new(cancel: "取消", confirm: "刪除", open: true)) { "確定要刪除嗎？" }

      assert_selector "ui-alert-dialog[default-open] ui-alert-dialog-content ui-alert-dialog-title", text: "確定要刪除嗎？", visible: :all
    end

    test "offers cancel first and confirm last, told apart by the close part's value" do
      render_inline(AlertDialogComponent.new(cancel: "取消", confirm: "刪除", open: true))

      assert_selector "ui-alert-dialog-close[value=cancel] + ui-alert-dialog-close[value=confirm]", visible: :all
      assert_selector "ui-alert-dialog-close[value=cancel] button[type=button]", text: "取消", visible: :all
      assert_selector "ui-alert-dialog-close[value=confirm] button.cut-fill-destructive[type=button]", text: "刪除", visible: :all
    end

    test "stays closed until asked" do
      render_inline(AlertDialogComponent.new(cancel: "取消", confirm: "刪除"))

      assert_no_selector "ui-alert-dialog[default-open]", visible: :all
      assert_selector "ui-alert-dialog-content[hidden]", visible: :all
    end
  end
end
