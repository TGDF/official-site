# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AdminSlotsWithJavaScriptTest < JavaScriptSystemTestCase
    setup do
      sign_in admin_users(:admin)
      [ 1, 2, 3, 4 ].each { |order| Room.create!(name: "R#{order}", order:) }
    end

    test "checks the rooms between the first and last checked ones" do
      visit new_admin_slot_path
      check "R1"
      check "R3"

      %w[R1 R2 R3].each { assert_checked_field _1 }
      assert_no_checked_field "R4"
    end

    test "checks every room at once" do
      visit new_admin_slot_path
      click_on "全部場地"

      %w[R1 R2 R3 R4].each { assert_checked_field _1 }
    end
  end
end
