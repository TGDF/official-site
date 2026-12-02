# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  module IndieSpace
    class OptionsWithJavaScriptTest < JavaScriptSystemTestCase
      setup { sign_in_through_form }

      test "updates the indie space description" do
        visit_admin "設定", group: "獨立遊戲空間"
        fill_in_form :site, indie_space_description: "The Indie Space Description"
        submit_with "更新網站"
        visit "/indie_spaces"

        assert_text "The Indie Space Description"
      end
    end
  end
end
