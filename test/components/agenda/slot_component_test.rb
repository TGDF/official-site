# frozen_string_literal: true

require "test_helper"

module Agenda
  class SlotComponentTest < ViewComponent::TestCase
    setup do
      @room = Room.create!(name: "R1", order: 1)
      @talk = sessions(:keynote)
      @talk.update!(language: "ZH", translated_language: "EN")
      SessionSpeaker.create!(session: @talk, speaker: speakers(:speaker))
      @talk.tags << tags(:game_design)
    end

    test "shows a session as its heading, linked to its first speaker, with its speakers, language and tags" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), rooms: "R1"))

      assert_selector "article h3", text: "開幕演講"
      assert_link "開幕演講", href: "/speakers/sample-speaker"
      assert_link speakers(:speaker).name
      assert_text "ZH → EN"
      assert_text "遊戲設計"
      assert_selector "article p.lg\\:hidden", text: "R1"
    end

    test "draws a detailed slot as a square muted card and a compact one as a rounded, closer one" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", title: "休息")))

      assert_equal look(:card, variant: :muted, shape: :square, padding: :part, class: look(:agenda_slot)).split.sort, classes(page.find("article"))

      render_inline(SlotComponent.new(slot: place("12:00", "12:15", title: "休息"), compact_below: 30))

      assert_equal look(:card, variant: :muted, shape: :surface, padding: :compact, class: look(:agenda_slot)).split.sort, classes(page.find("article"))
    end

    test "draws what its interactions let the person do" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", title: "休息"), interactions: [ :resizable ]))

      assert_includes classes(page.find("article")), "data-resizing:absolute"
    end

    test "shows a break's title without a link" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", title: "休息")))

      assert_selector "article h3", text: "休息"
      assert_no_link
    end

    test "shows only the time and heading of a slot shorter than compact_below" do
      render_inline(SlotComponent.new(slot: place("10:00", "10:15", session_id: @talk.id), rooms: "R1", compact_below: 30))

      assert_selector "article[data-compact]", text: "10:00 - 10:15"
      assert_link "開幕演講"
      assert_no_link speakers(:speaker).name
      assert_no_text "ZH → EN"
      assert_no_text "遊戲設計"
      assert_no_text "R1"
    end

    test "shows everything in a slot as long as compact_below" do
      render_inline(SlotComponent.new(slot: place("10:00", "10:30", session_id: @talk.id), compact_below: 30))

      assert_no_selector "[data-compact]"
      assert_text "遊戲設計"
    end

    test "marks a slot holding neither a session nor a title as empty, showing only its time" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00"), rooms: "R1", data: { update_url: "/slots/1" }))

      assert_selector "article[data-empty][data-update-url='/slots/1']" do |slot|
        assert_equal "10:00 - 11:00", slot.text.strip
      end
      assert_no_selector "h3"
    end

    test "makes its time and heading one link of its own, with its speakers as plain text, as the editor's part" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), tag: "agenda-slot", link: { href: "/slots/1/edit" }, value: 1)) do
        "handles"
      end

      element = page.find("agenda-slot[value='1']")
      element.assert_selector "a[href='/slots/1/edit']", text: /10:00 - 11:00.*開幕演講/m
      element.assert_text speakers(:speaker).name
      element.assert_selector "a[href]", count: 1
      element.assert_text "handles"
    end

    test "names its time from period:, as a speaker's page names the day or a session not yet in a slot" do
      render_inline(SlotComponent.new(slot: Slot.new(session: @talk), period: "TBA")) { "description" }

      assert_selector "article p", text: "TBA"
      assert_selector "article h3", text: "開幕演講"
      assert_text "description"
    end

    test "reads at the page's text size in a speaker's profile" do
      render_inline(SlotComponent.new(slot: Slot.new(session: @talk), period: "TBA", context: :profile))

      assert_empty look(:heading, role: :subtitle).split - classes(page.find("article h3"))
      assert_empty look(:text, role: :body).split - classes(page.find("article p", text: "TBA"))
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)

    def classes(element) = element[:class].split.sort

    def place(starts_at, ends_at, **attributes)
      Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: [ @room.id ], **attributes)
    end
  end
end
