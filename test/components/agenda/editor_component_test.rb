# frozen_string_literal: true

require "test_helper"

module Agenda
  class EditorComponentTest < ViewComponent::TestCase
    setup do
      @day = days(:day_one)
      @rooms = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
    end

    test "shows the day from 09:00 to 18:00 in five-minute rows" do
      render_editor

      assert_includes grid_style, "repeat(108, 0.75rem)"
      assert_equal (9..17).map { |hour| format("%02d:00", hour) }, page.all("div", text: /\A\d\d:00\z/).map(&:text)
    end

    test "widens the day to the whole hours its slots reach" do
      place("08:10", "09:00", @rooms[0], title: "報到")
      place("18:00", "19:20", @rooms[0], title: "晚宴")

      render_editor

      assert_includes grid_style, "repeat(144, 0.75rem)"
      assert_selector "div", text: "08:00"
      assert_selector "div", text: "19:00"
    end

    test "places a slot by its minutes and across its rooms" do
      place("10:10", "10:55", *@rooms, title: "短講")

      render_editor

      # 10:10 is 14 rows after 09:00, under the header row; 10:55 ends 9 rows later.
      assert_selector "agenda-slot[style='--row: 16 / 25; --column: 2 / 4'][lane='0'][span='2'][starts-at='610'][ends-at='655']", text: "短講"
    end

    test "opens a room's form and a slot's form in the editor's dialog" do
      slot = place("10:00", "11:00", @rooms[0], title: "午休")

      render_editor

      assert_selector "a[href='/admin/rooms/#{@rooms[0].id}/edit'][data-turbo-frame=agenda_dialog][aria-label='編輯R1']"
      assert_selector "agenda-slot a[href='/admin/slots/#{slot.id}/edit'][data-turbo-frame=agenda_dialog]", text: "午休"
      assert_selector "a[href='/admin/rooms/new'][data-turbo-frame=agenda_dialog][aria-label='新增場地']"
    end

    test "draws whole hours solid and the marks between them dashed" do
      render_editor

      assert_selector "[data-minute='600']:not(.border-dashed)", visible: :all
      assert_selector "[data-minute='615'].border-dashed", visible: :all
    end

    test "tells a slot kept for later apart from one that shows something" do
      place("10:00", "11:00", @rooms[0], title: "午休")
      place("11:00", "12:00", @rooms[0])

      render_editor

      assert_selector "agenda-slot.bg-card:not(.border-dashed)", text: "午休"
      assert_selector "agenda-slot.border-dashed:not(.bg-card)", text: "11:00 - 12:00"
    end

    test "gives every room a name to reorder and a lane to draw and drop on" do
      render_editor

      assert_equal %w[R1 R2], page.all("agenda-room").map { _1.text.strip }
      assert_equal @rooms.map { "lane:#{_1.id}" }, page.all("agenda-lane", visible: :all).map { _1["data-list"] }
    end

    test "shows a slot's session inside it and keeps a place for one only in an empty slot" do
      keynote = sessions(:keynote)
      held = place("10:00", "11:00", @rooms[0], session_id: keynote.id)
      empty = place("11:00", "12:00", @rooms[0])

      render_editor

      assert_selector "agenda-slot[value='#{held.id}'][session='#{keynote.id}']", text: keynote.subject
      assert_no_selector "agenda-hold[data-list='slot:#{held.id}']"
      assert_selector "agenda-hold[data-list='slot:#{empty.id}']", visible: :all
      assert_no_selector "agenda-session[value='#{keynote.id}']"
    end

    test "draws a session the same unscheduled and in its slot" do
      Session.create!(subject: "閉幕", description: "閉幕", slot: place("11:00", "12:00", @rooms[0]))

      render_editor

      look = ->(card) { card[:class].split & Ui::CardComponent::VARIANTS[:raised].split }
      unscheduled = page.find("agenda-tray agenda-session")
      scheduled = page.find("agenda-slot div.bg-card", text: "閉幕")
      assert_equal look.(unscheduled), look.(scheduled)
      assert_equal Ui::CardComponent::VARIANTS[:raised].split.sort, look.(scheduled).sort
      assert_equal [ "text-xs" ], [ unscheduled, scheduled ].map { _1.find("span")[:class] }.uniq
    end

    private

    def place(starts_at, ends_at, *rooms, **attributes)
      Slot.create!(day: @day, starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
    end

    def render_editor
      with_request_url("/admin/agenda") do
        render_inline(EditorComponent.new(day: @day, rooms: Room.where(id: @rooms), slots: @day.slots.in_schedule, unscheduled: Session.where(slot_id: nil)))
      end
    end

    def grid_style = page.find("div.grid")[:style]
  end
end
