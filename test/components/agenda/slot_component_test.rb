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

    test "shows a session as its heading, linked to its first speaker, with its speaker and their title, languages and tags" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), rooms: "R1"))

      assert_selector "article h3", text: "開幕演講"
      assert_link "開幕演講", href: "/speakers/sample-speaker"
      assert_link speakers(:speaker).name
      assert_text speakers(:speaker).title
      assert_selector "article span:has(> svg[data-icon=languages])", text: "ZH → EN"
      assert_text "遊戲設計"
      assert_selector "article [data-testid=slot-rooms]", text: "R1"
    end

    test "names several speakers without their titles, and no language when it is the page's" do
      @talk.update!(translated_language: nil)
      SessionSpeaker.create!(session: @talk, speaker: Speaker.create!(name: "第二位", title: "製作人", slug: "second", description: "介紹", avatar: fixture_file_upload("Aotoki.jpg")))
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.reload.id), rooms: "R1"))

      assert_selector "article p", text: "#{speakers(:speaker).name}、第二位"
      assert_no_text "製作人"
      assert_no_text "ZH"
    end

    test "names a language that is not the page's without interpretation" do
      @talk.update!(translated_language: nil)
      I18n.with_locale(:en) { render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.reload.id), rooms: "R1")) }

      assert_selector "article span:has(> svg[data-icon=languages])", text: "ZH"
    end

    test "names its time unless it is untimed, where a break still names its end below lg" do
      talk = place("10:00", "11:00", session_id: @talk.id)
      render_inline(SlotComponent.new(slot: talk))
      assert_selector "article p", text: "10:00–11:00"

      render_inline(SlotComponent.new(slot: talk, untimed: true))
      assert_no_text "11:00"

      render_inline(SlotComponent.new(slot: place("12:00", "13:00", title: "休息"), untimed: true))
      assert_selector "article span.lg\\:hidden", text: "到 13:00"
    end

    test "keeps its speakers back while they are to be announced" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), rooms: "R1", featured: true, tba: :speakers))

      assert_selector "article h3", text: "開幕演講"
      assert_text "講者尚未公布"
      assert_text "遊戲設計"
      assert_no_text speakers(:speaker).name
      assert_no_selector "a, img"
    end

    test "keeps the whole session back while it is to be announced, but its time and rooms" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), rooms: "R1", tba: :session))

      assert_selector "article h3.text-muted-foreground", text: "議程內容尚未公布"
      assert_selector "article p", text: "10:00–11:00"
      assert_selector "article [data-testid=slot-rooms]", text: "R1"
      [ "開幕演講", speakers(:speaker).name, "遊戲設計", "EN" ].each { |held| assert_no_text held }
      assert_no_selector "a"
    end

    test "refuses to keep back a part it does not know" do
      assert_raises(ArgumentError) { SlotComponent.new(slot: Slot.new, tba: :speaker) }
    end

    test "says on its ribbon that it is the whole venue's, and that it runs" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), aria: { current: "time" }))

      assert_selector "article [data-testid=slot-rooms]", text: "全場"
      assert_selector "article[aria-current=time] p span", text: "進行中"
    end

    test "draws a session as a quiet card with its time on a ribbon, and a compact slot as a closer one" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id)))

      assert_equal look(:surface, variant: :muted, class: look(:item)).split.sort, classes(page.find("article"))
      assert_empty look(:ribbon).split - classes(page.find("article p", text: "10:00–11:00"))

      render_inline(SlotComponent.new(slot: place("12:00", "12:15", title: "休息"), compact_below: 30))

      assert_equal look(:surface, variant: :muted, padding: :xs, class: look(:agenda_slot)).split.sort, classes(page.find("article"))
    end

    test "keeps one speaker's name a link of its own above the card's, as several speakers' are" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id)))

      assert_selector "article p a.relative.hover\\:decoration-current:not([data-stretched])", text: speakers(:speaker).name
    end

    test "shows the first speaker of a featured session" do
      speakers(:speaker).update!(avatar: fixture_file_upload("Aotoki.jpg"))
      with_request_url("/") { render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), featured: true)) }

      assert_selector "article img[width='384'][height='384'][alt='']"
    end

    test "shows a break's title between two rules, without a link" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", title: "休息")))

      assert_selector "article > hr + div + hr"
      assert_selector "article h3", text: "休息"
      assert_no_link
    end

    test "shows only the time and heading of a slot shorter than compact_below" do
      render_inline(SlotComponent.new(slot: place("10:00", "10:15", session_id: @talk.id), rooms: "R1", compact_below: 30))

      assert_selector "article[data-compact]", text: "10:00–10:15"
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
        assert_equal "10:00–11:00", slot.text.strip
      end
      assert_no_selector "h3"
    end

    test "makes its time and heading one link of its own, with its speakers as plain text, as the editor's part" do
      render_inline(SlotComponent.new(slot: place("10:00", "11:00", session_id: @talk.id), tag: "agenda-slot", link: { href: "/slots/1/edit" }, value: 1)) do
        "handles"
      end

      element = page.find("agenda-slot[value='1']")
      element.assert_selector "a[href='/slots/1/edit']", text: /10:00–11:00.*開幕演講/m
      element.assert_text speakers(:speaker).name
      element.assert_selector "a[href]", count: 1
      element.assert_text "handles"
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
