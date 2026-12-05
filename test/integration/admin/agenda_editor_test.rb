# frozen_string_literal: true

require "test_helper"

module Admin
  # The agenda editor shows one day at a time, and the forms it opens in its dialog close by
  # reloading it once they save.
  class AgendaEditorTest < ActionDispatch::IntegrationTest
    FRAME = { "Turbo-Frame" => "agenda_dialog" }.freeze

    setup do
      sign_in admin_users(:admin)
      @first = days(:day_one)
      @second = Day.create!(label: "Day 2", date: @first.date + 1)
      @room = rooms(:main_hall)
    end

    test "holds the editor in a card titled like other admin pages" do
      get admin_agenda_path

      assert_select "main div.shadow-xs:has(h2)" do
        assert_select "h2", text: "議程編輯"
        assert_select "[role=tablist]"
        assert_select "[data-controller=agenda-editor]"
      end
    end

    test "shows the first day's tab and grid when no day is asked for" do
      get admin_agenda_path

      assert_select "[role=tab][aria-selected=true]", text: /Day 1/
      assert_select "[role=tab][aria-selected=false][href='#{admin_agenda_path(day: @second.id)}']", text: /Day 2/
      assert_select "[data-controller=agenda-editor][data-agenda-editor-day-value='#{@first.id}']"
      assert_select "turbo-frame#agenda_dialog"
    end

    test "shows the day its tab asks for" do
      get admin_agenda_path(day: @second.id)

      assert_select "[role=tab][aria-selected=true]", text: /Day 2/
      assert_select "[data-agenda-editor-day-value='#{@second.id}']"
    end

    test "asks for a day before any slot when there is none" do
      Day.destroy_all

      get admin_agenda_path

      assert_select "[role=tablist]", count: 0
      assert_select "p", text: "還沒有日期，先新增一天再安排時段"
      assert_select "a[href='#{new_admin_day_path}'][data-turbo-frame=agenda_dialog]"
    end

    test "asks for a room before the grid when the day has none" do
      Room.destroy_all

      get admin_agenda_path

      assert_select "[role=tabpanel] [data-controller=agenda-editor]", count: 0
      assert_select "[role=tabpanel] p", text: "這一天還沒有場地，新增場地後就能在格子上拖出時段"
      assert_select "[role=tabpanel] a[href='#{new_admin_room_path}'][data-turbo-frame=agenda_dialog]"
    end

    test "fills a new slot's form with the day, time and rooms a drag selected" do
      get new_admin_slot_path(slot: { day_id: @second.id, starts_at: "10:15", ends_at: "11:00", room_ids: [ @room.id ] }), headers: FRAME

      assert_select "turbo-frame#agenda_dialog dialog" do
        assert_select "select[name='slot[day_id]'] option[selected][value='#{@second.id}']"
        assert_select "input[name='slot[starts_at]'][value^='10:15']"
        assert_select "input[name='slot[ends_at]'][value^='11:00']"
        assert_select "input[type=checkbox][value='#{@room.id}'][checked]"
      end
    end

    test "puts a new room after the last one" do
      get new_admin_room_path, headers: FRAME

      assert_select "input[name='room[order]'][value='100']"
    end

    test "reloads the editor once a slot saves from its dialog" do
      post admin_slots_path, params: { slot: { day_id: @first.id, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "午休" } }, headers: FRAME

      assert_refreshes_editor
      assert_equal "午休", Slot.last.title
    end

    test "keeps a slot's dialog open with the reason it clashes" do
      Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "先排")

      post admin_slots_path, params: { slot: { day_id: @first.id, starts_at: "10:30", ends_at: "11:30", room_ids: [ @room.id ] } }, headers: FRAME

      assert_response :unprocessable_content
      assert_select "turbo-frame#agenda_dialog dialog", text: /先排/
    end

    test "reloads the editor once a day or a room changes from its dialog" do
      patch admin_day_path(@first), params: { day: { label: "第一天" } }, headers: FRAME
      assert_refreshes_editor

      patch admin_room_path(@room), params: { room: { name: "大廳" } }, headers: FRAME
      assert_refreshes_editor

      delete admin_day_path(@second), headers: FRAME
      assert_refreshes_editor
      assert_equal [ "第一天", "大廳" ], [ @first.reload.label, @room.reload.name ]
      assert_not Day.exists?(@second.id)
    end

    test "keeps a room's dialog open with the slot that still holds it" do
      Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "佔用中")

      delete admin_room_path(@room), headers: FRAME

      assert_response :unprocessable_content
      assert_select "turbo-frame#agenda_dialog dialog", text: /佔用中/
      assert Room.exists?(@room.id)
    end

    test "still returns to the list from a form on its own page" do
      patch admin_day_path(@first), params: { day: { label: "第一天" } }

      assert_redirected_to admin_days_path
    end

    private

    def assert_refreshes_editor
      assert_response :success
      assert_equal "text/vnd.turbo-stream.html", response.media_type
      assert_select "turbo-stream[action=refresh]:not([request-id])"
    end
  end
end
