# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class ManageSpeakersWithJavaScriptTest < JavaScriptSystemTestCase
    setup { sign_in_through_form }

    test "creates a speaker" do
      visit_admin "新增", group: "講者"
      fill_in_form :speaker, name: "Example", slug: "example", title: "Example Title", order: "1", description: "Example Content"
      attach_in_form :speaker, avatar: "TGDF.png"
      submit_with "新增講者"

      assert_css "tr td", text: "Example"
    end
  end
end
