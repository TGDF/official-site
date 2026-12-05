# frozen_string_literal: true

require "test_helper"

module Admin
  # A form page shows its form in a card, or in a dialog inside the frame that loaded it.
  class FormPanelsTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "shows a form on its own page in a card" do
      get new_admin_day_path

      assert_select "turbo-frame", count: 0
      assert_select "dialog[data-controller=dialog]", count: 0
      assert_select "h2", text: "新增日期"
    end

    test "shows a form a frame loads in a dialog inside that frame" do
      get edit_admin_day_path(days(:day_one)), headers: { "Turbo-Frame" => "agenda_dialog" }

      assert_select "turbo-frame#agenda_dialog dialog[data-controller=dialog]" do
        assert_select "h2", text: "編輯日期"
        assert_select "button[aria-label=關閉]"
        assert_select "form[action='#{admin_day_path(days(:day_one))}']"
        assert_select "a[data-action='dialog#close']", text: "取消"
      end
    end

    test "offers to delete the record beside the dialog's title, outside its form" do
      get edit_admin_day_path(days(:day_one)), headers: { "Turbo-Frame" => "agenda_dialog" }

      assert_select "dialog h2 + div form[action='#{admin_day_path(days(:day_one))}'] button[aria-label=刪除][data-turbo-confirm]"
      assert_select "dialog form[action='#{admin_day_path(days(:day_one))}'] input[name=_method][value=delete]", count: 1
    end

    test "offers to delete the record above the form when the page shows on its own" do
      get edit_admin_room_path(rooms(:main_hall))

      assert_select "form[action='#{admin_room_path(rooms(:main_hall))}'] input[name=_method][value=delete]", count: 1
      assert_select "form[action='#{admin_room_path(rooms(:main_hall))}'] button[aria-label=刪除]"
    end
  end
end
