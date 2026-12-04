# frozen_string_literal: true

require "test_helper"

module Ui
  class AlertDialogComponentTest < ViewComponent::TestCase
    test "asks with its message, labelled by it for assistive technology" do
      render_inline(AlertDialogComponent.new(cancel: "取消", confirm: "刪除", open: true)) { "確定要刪除嗎？" }

      message_id = page.find("p", text: "確定要刪除嗎？")[:id]
      assert_selector "dialog[open][role=alertdialog][aria-labelledby='#{message_id}']"
    end

    test "closes through its form, telling cancel from confirm by the button's value" do
      render_inline(AlertDialogComponent.new(cancel: "取消", confirm: "刪除", open: true))

      assert_selector "dialog form[method=dialog] button[type=submit][value=cancel][autofocus]", text: "取消"
      assert_selector "dialog form[method=dialog] button.bg-destructive[type=submit][value=confirm]", text: "刪除"
    end

    test "stays closed until asked" do
      render_inline(AlertDialogComponent.new(cancel: "取消", confirm: "刪除"))

      assert_no_selector "dialog[open]", visible: :all
    end
  end
end
