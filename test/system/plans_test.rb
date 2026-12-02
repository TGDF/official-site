# frozen_string_literal: true

require "application_system_test_case"

class PlansTest < ApplicationSystemTestCase
  test "shows a plan" do
    Plan.create!(name: "自訂票", content: "<strong>強調顯示</strong>", button_label: "立即預留")

    visit "/"

    assert_text "自訂票"
    assert_text "強調顯示"
    assert_text "立即預留"
  end
end
