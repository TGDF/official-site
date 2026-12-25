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

    test "titles the page and holds the day's actions, tabs and editor in a card" do
      get admin_agenda_path

      assert_select "main h1", text: "議程編輯"
      assert_select "main div.border-border.bg-background" do
        assert_select "ui-toolbar[aria-label=日期] ui-toolbar-link a[href='#{new_admin_day_path}'][data-turbo-frame=agenda_dialog]", text: "新增日期"
        assert_select "ui-tabs-list"
        assert_select "[data-controller=agenda-editor]"
      end
    end

    test "shows the first day's tab and grid when no day is asked for" do
      get admin_agenda_path

      assert_select "ui-tabs-tab > a[data-selected]", text: /Day 1/
      assert_select "ui-tabs-tab > a:not([data-selected])[href='#{admin_agenda_path(day: @second.id)}']", text: /Day 2/
      assert_select "[data-controller=agenda-editor][data-agenda-editor-day-value='#{@first.id}']"
      assert_select "turbo-frame#agenda_dialog"
    end

    test "shows the day its tab asks for" do
      get admin_agenda_path(day: @second.id)

      assert_select "ui-tabs-tab > a[data-selected]", text: /Day 2/
      assert_select "[data-agenda-editor-day-value='#{@second.id}']"
    end

    test "asks for a day before any slot when there is none" do
      Day.destroy_all

      get admin_agenda_path

      assert_select "ui-tabs-list", count: 0
      assert_select "p", text: "還沒有日期，先新增一天再安排時段"
      assert_select "a[href='#{new_admin_day_path}'][data-turbo-frame=agenda_dialog]"
    end

    test "asks for a room before the grid when the day has none" do
      Room.destroy_all

      get admin_agenda_path

      assert_select "ui-tabs-panel [data-controller=agenda-editor]", count: 0
      assert_select "ui-tabs-panel p", text: "這一天還沒有場地，新增場地後就能在格子上拖出時段"
      assert_select "ui-tabs-panel a[href='#{new_admin_room_path}'][data-turbo-frame=agenda_dialog]"
    end

    test "fills a new slot's form with the day, time and rooms a drag selected" do
      get new_admin_slot_path(slot: { day_id: @second.id, starts_at: "10:15", ends_at: "11:00", room_ids: [ @room.id ] }), headers: FRAME

      assert_select "turbo-frame#agenda_dialog ui-dialog" do
        assert_select "ui-select[name='slot[day_id]'][default-value='#{@second.id}']"
        assert_select "input[name='slot[starts_at]'][value^='10:15']"
        assert_select "input[name='slot[ends_at]'][value^='11:00']"
        assert_select "ui-checkbox-group[name='slot[room_ids][]'][default-value='#{@room.id}'] ui-checkbox[value='#{@room.id}'][data-checked]"
      end
    end

    test "fills a new slot's form with the session dragged in" do
      get new_admin_slot_path(slot: { day_id: @first.id, starts_at: "10:00", ends_at: "10:30", room_ids: [ @room.id ],
                                      session_id: sessions(:keynote).id }), headers: FRAME

      assert_select "ui-select[name='slot[session_id]'][default-value='#{sessions(:keynote).id}']"
    end

    test "lists only the sessions no slot holds beside the grid" do
      Session.create!(subject: "已排入", description: "已排入的議程", slot: Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ]))

      get admin_agenda_path

      assert_select "agenda-tray[aria-label=待排議程]" do
        assert_select "agenda-session[value='#{sessions(:keynote).id}']", text: "開幕演講"
        assert_select "agenda-session", count: 1
      end
    end

    test "moves a room to another column and redraws the editor" do
      side = Room.create!(name: "Side Hall", order: 1)

      patch admin_room_position_path(@room), params: { position: 0 }, headers: FRAME

      assert_refreshes_editor(notice: nil)
      assert_equal [ @room, side ], Room.all.to_a
    end

    test "opens the room's form with the reason when a move would split a slot" do
      side = Room.create!(name: "Side Hall", order: 1)
      third = Room.create!(name: "Third Hall", order: 2)
      Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ side.id, third.id ], title: "開幕")

      patch admin_room_position_path(@room), params: { position: 1 }, headers: FRAME

      assert_response :unprocessable_content
      assert_select "turbo-frame#agenda_dialog ui-dialog", text: /會拆開跨場地的時段：開幕/
      assert_equal [ side, third, @room ], Room.all.to_a
    end

    test "puts a new room after the last one, whatever order the form sends" do
      post admin_rooms_path, params: { room: { name: "Side Hall", order: 0 } }, headers: FRAME

      assert_equal 100, Room.find_by!(name: "Side Hall").order
    end

    test "keeps a room's column when its form sends an order" do
      patch admin_room_path(@room), params: { room: { name: "Main Hall", order: 1 } }, headers: FRAME

      assert_equal 99, @room.reload.order
    end

    test "reloads the editor once a slot saves from its dialog" do
      post admin_slots_path, params: { slot: { day_id: @first.id, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "午休" } }, headers: FRAME

      assert_refreshes_editor(notice: "已新增時段")
      assert_equal "午休", Slot.last.title
    end

    test "says a slot changed from its dialog, but not one dragged on the grid" do
      slot = Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "午休")
      fields = { day_id: @first.id, starts_at: "10:15", ends_at: "11:15", room_ids: [ @room.id ] }

      patch admin_slot_path(slot), params: { slot: fields, dragged: true }, headers: FRAME
      assert_refreshes_editor(notice: nil)

      patch admin_slot_path(slot), params: { slot: fields.merge(title: "午餐") }, headers: FRAME
      assert_refreshes_editor(notice: "已更新時段")

      delete admin_slot_path(slot), headers: FRAME
      assert_refreshes_editor(notice: "已刪除時段")
    end

    test "keeps a slot's dialog open with the reason it clashes" do
      Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "先排")

      post admin_slots_path, params: { slot: { day_id: @first.id, starts_at: "10:30", ends_at: "11:30", room_ids: [ @room.id ] } }, headers: FRAME

      assert_response :unprocessable_content
      assert_select "turbo-frame#agenda_dialog ui-dialog", text: /先排/
    end

    test "reloads the editor once a day or a room changes from its dialog" do
      patch admin_day_path(@first), params: { day: { label: "第一天" } }, headers: FRAME
      assert_refreshes_editor(notice: "已更新日期")

      patch admin_room_path(@room), params: { room: { name: "大廳" } }, headers: FRAME
      assert_refreshes_editor(notice: "已更新場地")

      delete admin_day_path(@second), headers: FRAME
      assert_refreshes_editor(notice: "已刪除日期")
      assert_equal [ "第一天", "大廳" ], [ @first.reload.label, @room.reload.name ]
      assert_not Day.exists?(@second.id)
    end

    test "keeps a room's dialog open with the slot that still holds it" do
      Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "佔用中")

      delete admin_room_path(@room), headers: FRAME

      assert_response :unprocessable_content
      assert_select "turbo-frame#agenda_dialog ui-dialog", text: /佔用中/
      assert Room.exists?(@room.id)
    end

    test "says why a room stays when its removal comes from outside the editor" do
      Slot.create!(day: @first, starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], title: "佔用中")

      delete admin_room_path(@room)

      assert_redirected_to admin_agenda_path
      assert_match "佔用中", flash[:alert]
    end

    test "says a room was added and removed from its dialog" do
      post admin_rooms_path, params: { room: { name: "Side Hall" } }, headers: FRAME
      assert_refreshes_editor(notice: "已新增場地")

      delete admin_room_path(Room.find_by!(name: "Side Hall")), headers: FRAME
      assert_refreshes_editor(notice: "已刪除場地")
    end

    test "returns to the editor from a save sent outside it" do
      patch admin_day_path(@first), params: { day: { label: "第一天" } }

      assert_redirected_to admin_agenda_path
    end

    private

    # The notice is the one the reloaded editor shows, if any.
    def assert_refreshes_editor(notice:)
      assert_response :success
      assert_equal "text/vnd.turbo-stream.html", response.media_type
      assert_select "turbo-stream[action=refresh]:not([request-id])"
      notice ? assert_equal(notice, flash[:notice]) : assert_nil(flash[:notice])
    end
  end
end
