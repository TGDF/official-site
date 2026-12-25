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
      assert_selector "div:has(> h1) ~ div.border-border.bg-background", text: "Form"
      assert_no_selector ".border-border.bg-background", text: "EN"
    end
  end
end
