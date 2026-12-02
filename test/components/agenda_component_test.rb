# frozen_string_literal: true

require "test_helper"

class AgendaComponentTest < ViewComponent::TestCase
  SESSION = {
    subject: "廟會、老街與點擊開發", speaker: "廖元瑜",
    begin_at: "2026-07-16 16:30", end_at: "17:00"
  }.freeze

  setup do
    @day = create(:agenda_day, label: "Day 1")
    @room = create(:room, name: "R0")
  end

  test "shows the day label" do
    render_agenda

    assert_text "Day 1"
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

  test "orders two sessions sharing a slot in the same room by time" do
    render_agenda(sessions: [
      SESSION,
      SESSION.merge(subject: "八點檔 IP 的遊戲化路徑", speaker: "Ray Hung",
                    begin_at: "2026-07-16 17:00", end_at: "17:30")
    ])

    assert_text(/16:30 - 17:00.*17:00 - 17:30/m)
  end

  test "shows a room that has no agenda" do
    render_agenda(rooms: [ @room, create(:room, name: "R1") ])

    assert_text "R1"
  end

  test "links the subject in a single track time slot" do
    render_agenda(time: create(:agenda_time, day: @day, label: "Day 1 - 09:15 - 09:30", single: true))

    assert_link "廟會、老街與點擊開發"
  end

  private

  def render_agenda(sessions: [ SESSION ], rooms: [ @room ],
                    time: create(:agenda_time, day: @day, label: "Day 1 - 16:30 - 17:30"))
    sessions.each_with_index { |attributes, order| create_session(attributes, order:, time:) }

    with_request_url("/agenda") { render_inline(AgendaComponent.new(day: @day, rooms:)) }
  end

  def create_session(attributes, order:, time:)
    agenda = create(:agenda, subject: attributes[:subject], language: :ZH, order:,
                             time:, room: @room, begin_at: attributes[:begin_at], end_at: attributes[:end_at])
    if attributes[:speaker].present?
      create(:agendas_speaker, agenda:, speaker: create(:speaker, name: attributes[:speaker]))
    end
    create(:agendas_tagging, agenda:, tag: create(:agenda_tag, name: "遊戲設計"))
  end
end
