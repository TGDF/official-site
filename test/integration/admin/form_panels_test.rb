# frozen_string_literal: true

require "test_helper"

module Admin
  # A day, room or slot form shows in a dialog inside the agenda editor's frame that loaded it;
  # asked for on its own, it sends the admin to the editor.
  class FormPanelsTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "shows a form a frame loads in a dialog inside that frame" do
      get edit_admin_day_path(days(:day_one)), headers: { "Turbo-Frame" => "agenda_dialog" }

      assert_select "turbo-frame#agenda_dialog ui-dialog[data-controller=dialog]" do
        assert_select "h2", text: "編輯日期"
        assert_select "button[aria-label=關閉]"
        assert_select "form[action='#{admin_day_path(days(:day_one))}']"
        assert_select "a[data-action='dialog#close']", text: "取消"
      end
    end

    test "offers to delete the record beside the dialog's title, outside its form" do
      get edit_admin_day_path(days(:day_one)), headers: { "Turbo-Frame" => "agenda_dialog" }

      assert_select "ui-dialog ui-dialog-title + div form[action='#{admin_day_path(days(:day_one))}'] button[aria-label=刪除][data-turbo-confirm]"
      assert_select "ui-dialog form[action='#{admin_day_path(days(:day_one))}'] input[name=_method][value=delete]", count: 1
    end

    test "shows the editor at a slot's day for its form asked for on its own" do
      slot = Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ rooms(:main_hall).id ])

      get edit_admin_slot_path(slot)

      assert_redirected_to admin_agenda_path(day: days(:day_one).id)
    end

    test "shows the editor at the day a new slot's form names" do
      get new_admin_slot_path(slot: { day_id: days(:day_one).id })

      assert_redirected_to admin_agenda_path(day: days(:day_one).id)
    end

    test "shows the editor at a day for its form asked for on its own" do
      get edit_admin_day_path(days(:day_one))

      assert_redirected_to admin_agenda_path(day: days(:day_one).id)
    end

    test "shows the editor for a room's form asked for on its own" do
      get new_admin_room_path

      assert_redirected_to admin_agenda_path
    end
  end
end
