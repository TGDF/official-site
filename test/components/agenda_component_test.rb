# frozen_string_literal: true

require "test_helper"

class AgendaComponentTest < ViewComponent::TestCase
  SESSION = {
    subject: "廟會、老街與點擊開發", speaker: "廖元瑜",
    begin_at: "2026-07-16 16:30", end_at: "17:00"
  }.freeze

  setup do
    @day = days(:day_one)
    @room = Room.create!(name: "R0", order: 1)
  end

  test "shows the day label" do
    render_agenda

    assert_text "Day 1"
  end

  test "shows the day's date under its label" do
    render_agenda

    assert_selector "h2 span.text-muted-foreground", text: @day.date.to_s
  end

  test "shows the time slot label" do
    render_agenda

    assert_text "Day 1 - 16:30 - 17:30"
  end

  test "shows the room name" do
    render_agenda

    assert_text "R0"
  end

  test "links the session subject" do
    render_agenda

    assert_link "廟會、老街與點擊開發"
  end

  test "links the speaker" do
    render_agenda

    assert_link "廖元瑜"
  end

  test "separates the speakers of a session with commas" do
    render_agenda(sessions: [ SESSION.merge(speaker: [ "廖元瑜", "Ray Hung" ]) ])

    assert_text "廖元瑜, Ray Hung"
  end

  test "shows the session language" do
    render_agenda

    assert_selector "article > p > span", exact_text: "ZH"
  end

  test "shows the session tag" do
    render_agenda

    assert_selector "article > p > span", exact_text: "遊戲設計"
  end

  test "shows the session time range" do
    render_agenda

    assert_selector "article > p", exact_text: "16:30 - 17:00"
  end

  test "shows the time range when the session time carries no date prefix" do
    render_agenda(sessions: [ SESSION.merge(begin_at: "16:30") ])

    assert_selector "article > p", exact_text: "16:30 - 17:00"
  end

  test "links the subject when the session has no time of its own" do
    render_agenda(sessions: [ SESSION.merge(begin_at: nil, end_at: nil) ])

    assert_link "廟會、老街與點擊開發"
  end

  test "shows no time range when the session has no time of its own" do
    render_agenda(sessions: [ SESSION.merge(begin_at: nil, end_at: nil) ])

    assert_no_text "16:30 - 17:00"
  end

  test "shows the subject when the session has no speaker yet" do
    render_agenda(sessions: [ SESSION.merge(speaker: nil) ])

    assert_text "廟會、老街與點擊開發"
  end

  test "does not link the subject when the session has no speaker yet" do
    render_agenda(sessions: [ SESSION.merge(speaker: nil) ])

    assert_no_link "廟會、老街與點擊開發"
  end

  test "leaves out the speaker line of a session with no speaker yet" do
    render_agenda(sessions: [ SESSION.merge(speaker: nil) ])

    assert_selector "article h3", text: "廟會、老街與點擊開發"
    assert_no_selector "article p:empty"
  end

  test "orders two sessions sharing a slot in the same room by time" do
    render_agenda(sessions: [
      SESSION,
      SESSION.merge(subject: "八點檔 IP 的遊戲化路徑", speaker: "Ray Hung",
                    begin_at: "2026-07-16 17:00", end_at: "17:30")
    ])

    assert_text(/16:30 - 17:00.*17:00 - 17:30/m)
  end

  test "shows a room that has no agenda" do
    render_agenda(rooms: [ @room, Room.create!(name: "R1", order: 2) ])

    assert_text "R1"
  end

  test "shows TBA in a room that has no session yet" do
    render_agenda(rooms: [ @room, Room.create!(name: "R1", order: 2) ])

    assert_text "TBA"
  end

  test "links the subject in a single track time slot" do
    render_agenda(time: create_time("Day 1 - 09:15 - 09:30", single: true))

    assert_link "廟會、老街與點擊開發"
  end

  private

  def render_agenda(sessions: [ SESSION ], rooms: [ @room ],
                    time: create_time("Day 1 - 16:30 - 17:30"))
    sessions.each_with_index { |attributes, order| create_session(attributes, order:, time:) }

    with_request_url("/agenda") { render_inline(AgendaComponent.new(day: @day, rooms:)) }
  end

  def create_session(attributes, order:, time:)
    agenda = Session.create!(subject: attributes[:subject], description: "<p>議程介紹</p>", language: :ZH, order:,
                            time:, room: @room, begin_at: attributes[:begin_at], end_at: attributes[:end_at])
    Array(attributes[:speaker]).each_with_index { |name, index| create_speaker(agenda, name, index) }
    SessionTagging.create!(session: agenda, tag: tags(:game_design))
  end

  def create_time(label, single: false)
    AgendaTime.create!(day: @day, label:, order: 1, single:)
  end

  def create_speaker(agenda, name, index)
    speaker = Speaker.create!(name:, slug: "speaker-#{agenda.order}-#{index}", description: "<p>講者介紹</p>",
                              avatar: fixture_file_upload("Aotoki.jpg"))
    SessionSpeaker.create!(session: agenda, speaker:)
  end
end
