# frozen_string_literal: true

require "test_helper"

module Templates
  class FormComponentTest < ViewComponent::TestCase
    test "titles the page with its h1 and puts the tabs above the surface holding the form" do
      render_inline(FormComponent.new(title: "編輯標籤")) do |page|
        page.with_tabs { "EN" }
        "Form"
      end

      assert_selector "h1", text: "編輯標籤"
      assert_selector "div:has(> h1) ~ div.rounded-surface", text: "Form"
      assert_no_selector ".rounded-surface", text: "EN"
    end

    test "centres the title inside a narrow card" do
      render_inline(FormComponent.new(title: "TGDF", description: "使用通行金鑰", layout: :centered)) { "Form" }

      assert_selector "div.max-w-dialog-narrow .rounded-surface .text-center h1", text: "TGDF"
      assert_selector "h1 + p.text-caption", text: "使用通行金鑰"
      assert_selector ".rounded-surface", text: "Form"
    end

    test "centres a secondary action under the form" do
      render_inline(FormComponent.new(title: "TGDF", layout: :centered)) do |page|
        page.with_secondary_action { "取消" }
        "Form"
      end

      assert_selector ".rounded-surface div.justify-center", text: "取消"
    end
  end
end
