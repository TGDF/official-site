# frozen_string_literal: true

require "test_helper"

module Templates
  class FormComponentTest < ViewComponent::TestCase
    test "titles the page with its h1 and puts the tabs above the form" do
      render_inline(FormComponent.new(title: "編輯標籤")) do |page|
        page.with_tabs { "EN" }
        "Form"
      end

      assert_selector "h1", text: "編輯標籤"
      assert_operator page.text.index("EN"), :<, page.text.index("Form")
    end
  end
end
