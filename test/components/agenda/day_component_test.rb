# frozen_string_literal: true

require "test_helper"

module Agenda
  class DayComponentTest < ViewComponent::TestCase
    setup do
      @day = days(:day_one)
      @rooms = [ 1, 2, 3 ].map { |order| Room.create!(name: "R#{order}", order:) }
    end

    test "shows every room as a column, even one without slots" do
      place("10:00", "11:00", @rooms[0], title: "午休")

      render_day

      assert_selector "div[style*='repeat(3, ']"
      assert_selector "[data-agenda-filter-target=grid][data-rooms='#{@rooms.map(&:id).join(' ')}']"
    end

    test "places a slot across its time rows and its rooms" do
      place("09:00", "10:00", @rooms[0], title: "報到")
      place("10:00", "12:00", @rooms[1], @rooms[2], title: "Keynote")
      place("10:00", "11:00", @rooms[0], title: "短講")

      render_day

      assert_selector "article[style='grid-row: 2 / 4; grid-column: 3 / 5']", text: "Keynote"
      assert_selector "article[style='grid-row: 2 / 3; grid-column: 2 / 3']", text: "短講"
    end

    test "keeps a break alone on the line of its start time, and sessions or several breaks below theirs" do
      place("09:00", "10:00", @rooms[0], title: "報到")
      place("10:00", "11:30", @rooms[0], session: sessions(:keynote))
      place("12:00", "13:00", @rooms[0], title: "午餐")
      place("12:00", "13:00", @rooms[1], title: "交流")

      render_day

      looks = [ true, false, false ].map { |line| DesignSystem.registry.look(:agenda_day, :section, line:).split.sort }
      assert_equal looks, page.all("[data-agenda-filter-target=section]").map { _1[:class].split.sort }
    end

    test "lists slots by start time, naming their rooms below lg" do
      place("10:00", "11:00", @rooms[1], title: "後")
      place("09:00", "10:00", @rooms[0], @rooms[1], title: "先")

      render_day

      assert_equal %w[先 後], page.all("article h3").map { _1.text.strip }
      assert_equal [ "R1, R2", "R2" ], page.all("article [data-testid=slot-rooms]").map { _1.text.strip }
    end

    test "names no room for a slot over every room of the day" do
      place("09:00", "10:00", *@rooms, title: "報到")

      render_day

      assert_no_selector "article [data-testid=slot-rooms]"
      assert_no_selector "article[data-rooms]"
    end

    test "names each period once, and the whole time of a session that fills only a part of it" do
      place("09:00", "10:00", *@rooms, title: "報到")
      place("10:00", "11:00", @rooms[0], session: talk("整場"))
      place("10:00", "10:20", @rooms[1], session: talk("前段"))
      place("10:20", "11:00", @rooms[1], session: talk("後段"))

      render_day

      starts = page.all("[data-agenda-filter-target=section] > div:not(.lg\\:hidden)")
      assert_equal [ [ "09:00", "到 10:00" ], [ "10:00", "到 11:00" ] ], starts.map { |start| [ start.find("time.lg\\:block").text, start.find("span", text: "到").text ] }
      assert_equal({ "整場" => "R1", "前段" => "R2 10:00–10:20", "後段" => "R2 10:20–11:00" },
                   page.all("article:has(h3 a)").to_h { |slot| [ slot.find("h3").text.strip, slot.all("p:first-child > span:not(.hidden)").map(&:text).join(" ") ] })
    end

    test "names the room of a session where the venue is one room" do
      place("10:00", "11:00", @rooms[0], session: sessions(:keynote))
      @rooms = @rooms.first(1)

      render_day

      assert_selector "article [data-testid=slot-rooms]", text: "R1"
    end

    test "gives each slot, start time and row its times, and each slot its rooms, for the scripts" do
      place("09:00", "10:00", @rooms[0], @rooms[1], title: "報到")
      place("09:00", "10:30", @rooms[2], title: "長")

      render_day

      assert_selector "[data-agenda-filter-target=day][data-agenda-now-target=day][data-date='2026-07-16'][data-time-zone='Asia/Taipei']"
      assert_selector "article[data-starts-at='09:00'][data-ends-at='10:00'][data-rooms='#{@rooms[0].id} #{@rooms[1].id}']", text: "報到"
      assert_selector "div[data-starts-at='09:00'][data-ends-at='10:30'] time", text: "09:00"
    end

    test "gives each session a star and an anchor, and a break neither" do
      place("09:00", "10:00", @rooms[0], session: talk("短講"))
      place("10:00", "11:00", @rooms[0], title: "午休")

      render_day

      id = Session.find_by!(slot: Slot.find_by!(starts_at: "09:00")).id
      assert_selector "article#session-#{id}[data-session='#{id}'] ui-toggle[data-session='#{id}'] button[aria-label='收藏：短講']"
      assert_selector "ui-toggle", count: 1
    end

    test "gives each session its languages and tags for the filter, and a break neither" do
      interpreted = talk("口譯場")
      interpreted.update!(language: "EN", translated_language: "ZH", tags: [ tags(:game_design) ])
      place("09:00", "10:00", @rooms[0], session: interpreted)
      place("10:00", "11:00", @rooms[0], title: "午休")

      render_day

      assert_selector "article[data-languages='EN ZH'][data-tags='#{tags(:game_design).id}']", text: "口譯場"
      assert_no_selector "article[data-languages], article[data-tags]", text: "午休"
      assert_selector "[data-agenda-filter-target=none][hidden]", text: "這天沒有符合的場次", visible: :all
    end

    test "heads each start time once, before its slots, below lg" do
      place("09:00", "10:00", *@rooms, title: "報到")
      place("10:00", "11:00", @rooms[0], title: "短講")
      place("10:00", "10:30", @rooms[1], title: "閃電")
      place("10:30", "11:00", @rooms[1], title: "接續")

      render_day

      sequence = page.all("time.lg\\:hidden, article h3", visible: :all).map { _1.text(:all).strip }
      assert_equal %w[09:00 報到 10:00 短講 閃電 10:30 接續], sequence
    end

    test "hides a slot holding neither a session nor a title from visitors" do
      place("10:00", "11:00", @rooms[0])

      render_day

      assert_no_selector "article"
    end

    test "links a session to its first speaker, with its speakers, language and tags" do
      talk = sessions(:keynote)
      talk.update!(language: "ZH", translated_language: "EN")
      SessionSpeaker.create!(session: talk, speaker: speakers(:speaker))
      talk.tags << tags(:game_design)
      place("10:00", "11:00", @rooms[0], session_id: talk.id)

      render_day

      assert_link "開幕演講", href: "/speakers/sample-speaker"
      assert_link speakers(:speaker).name
      assert_text "ZH → EN"
      assert_text "遊戲設計"
    end

    private

    def place(starts_at, ends_at, *rooms, **attributes)
      Slot.create!(day: @day, starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
    end

    def talk(subject) = Session.create!(subject:, description: "介紹", language: "ZH", speakers: [ speakers(:speaker) ])

    def render_day(**)
      day = Day.includes(slots: [ :rooms, { session: %i[speakers tags] } ]).find(@day.id)
      render_inline(DayComponent.new(day:, rooms: @rooms, **))
    end
  end
end
