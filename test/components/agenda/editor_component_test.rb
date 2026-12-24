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

      assert_includes grid_style, "repeat(108, var(--spacing-agenda-row))"
      assert_equal (9..17).map { |hour| format("%02d:00", hour) }, page.all("div", text: /\A\d\d:00\z/).map(&:text)
    end

    test "widens the day to the whole hours its slots reach" do
      place("08:10", "09:00", @rooms[0], title: "報到")
      place("18:00", "19:20", @rooms[0], title: "晚宴")

      render_editor

      assert_includes grid_style, "repeat(144, var(--spacing-agenda-row))"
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

      assert_selector "agenda-slot:not([data-empty])", text: "午休"
      assert_selector "agenda-slot[data-empty]", text: "11:00 - 12:00"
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

    test "shows a slot's session as its heading, the way a title shows" do
      Session.create!(subject: "閉幕", description: "閉幕", slot: place("11:00", "12:00", @rooms[0]))
      place("12:00", "13:00", @rooms[0], title: "午休")

      render_editor

      session, title = [ "閉幕", "午休" ].map { page.find("agenda-slot a h3", text: _1)[:class] }
      assert_equal title, session
      assert_no_selector "agenda-slot .bg-background"
    end

    test "shows a long slot's speakers, language and tags as the front does, inside one link to its form" do
      talk = sessions(:keynote)
      talk.update!(language: "ZH", translated_language: "EN")
      SessionSpeaker.create!(session: talk, speaker: speakers(:speaker))
      talk.tags << tags(:game_design)
      slot = place("10:00", "11:00", @rooms[0], session_id: talk.id)

      render_editor

      element = page.find("agenda-slot[value='#{slot.id}']:not([data-compact])")
      element.assert_selector "a[href='/admin/slots/#{slot.id}/edit'] h3", text: talk.subject
      element.assert_text speakers(:speaker).name
      element.assert_text "ZH → EN"
      element.assert_text "遊戲設計"
      element.assert_selector "a[href]", count: 1
    end

    test "draws each part by what the person may do with it" do
      Session.create!(subject: "待排", description: "待排")
      place("10:00", "11:00", @rooms[0], title: "午休")

      render_editor

      assert_equal look(:agenda_editor, :tray), classes(page.find("agenda-tray"))
      assert_equal look(:agenda_editor, :session), classes(page.find("agenda-session", text: "待排"))
      assert_equal look(:agenda_editor, :room), classes(page.find("agenda-room", text: "R1"))
      assert_equal look(:agenda_editor, :hint), classes(page.find("agenda-hint", visible: :all))
      assert_includes classes(page.find("agenda-slot", text: "午休")), "data-resizing:absolute"
    end

    test "shows only the time and heading of a slot under an hour" do
      talk = sessions(:keynote)
      SessionSpeaker.create!(session: talk, speaker: speakers(:speaker))
      place("10:00", "10:45", @rooms[0], session_id: talk.id)

      render_editor

      assert_selector "agenda-slot[data-compact]", text: talk.subject
      assert_no_text speakers(:speaker).name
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

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...).split.sort

    def classes(element) = element[:class].split.sort
  end
end
