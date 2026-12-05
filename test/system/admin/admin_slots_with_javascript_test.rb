# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  class AdminSlotsWithJavaScriptTest < JavaScriptSystemTestCase
    setup do
      sign_in admin_users(:admin)
      [ 1, 2, 3, 4 ].each { |order| Room.create!(name: "R#{order}", order:) }
    end

    test "checks the rooms between the first and last checked ones" do
      within_new_slot_dialog do
        check_label "R1"
        check_label "R3"

        assert_checked_rooms "R1", "R2", "R3"
        assert_equal "indeterminate", room("全部場地").evaluate_script("this.checked")
      end
    end

    test "checks every room at once" do
      within_new_slot_dialog do
        check_label "全部場地"

        assert_checked_rooms(*Room.all.map(&:name))
      end
    end

    test "saves the rooms the group filled in" do
      within_new_slot_dialog do
        fill_in "開始時間", with: Time.zone.parse("12:00")
        fill_in "結束時間", with: Time.zone.parse("13:00")
        check_label "R2"
        check_label "R4"
        fill_in "標題", with: "午休"
        click_on "新增時段"
      end

      assert_css "agenda-slot", text: "午休"
      assert_equal %w[R2 R3 R4], Slot.last.rooms.map(&:name).sort
    end

    private

    def room(name) = find("label", text: name, exact_text: true).sibling("ui-checkbox")

    def assert_checked_rooms(*names)
      assert_css "ui-checkbox[data-checked]:not([parent])", count: names.size
      assert_equal names, all("ui-checkbox[data-checked]:not([parent])").map { _1.sibling("label").text }
    end

    def within_new_slot_dialog(&)
      visit admin_agenda_path
      within("main") { click_on "新增時段" }
      within(find("[role=dialog][data-open]", text: "新增時段"), &)
    end
  end
end
