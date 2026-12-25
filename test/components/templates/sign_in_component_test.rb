# frozen_string_literal: true

require "test_helper"

module Templates
  class SignInComponentTest < ViewComponent::TestCase
    test "centres the title inside a narrow card" do
      render_inline(SignInComponent.new(title: "TGDF", description: "使用通行金鑰")) { "Form" }

      assert_selector "div.max-w-md .border-border.bg-background .text-center h1", text: "TGDF"
      assert_selector "h1 + p.text-body", text: "使用通行金鑰"
      assert_selector ".border-border.bg-background", text: "Form"
    end

    test "centres a secondary action under the form" do
      render_inline(SignInComponent.new(title: "TGDF")) do |page|
        page.with_secondary_action { "取消" }
        "Form"
      end

      assert_selector ".border-border.bg-background div.justify-center", text: "取消"
    end
  end
end
