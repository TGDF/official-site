# frozen_string_literal: true

# @display theme front
# A session in the agenda: its own time, subject, speakers, language and tags, each part shown
# only when the session has it. Shown in a one-room agenda, the real cell that spaces it.
#
# - Level: Part of Agenda
# - Kind: Domain
# - Used in: app/components/agenda_time_component.rb
class AgendaSessionComponentPreview < ViewComponent::Preview
  # A session with its own time, speakers, language and tags; the subject links to the first speaker.
  def default
    agenda = Agenda.new(subject: "廟會、老街與點擊開發", begin_at: "16:30", end_at: "17:00", language: "ZH")
    agenda.speakers.build(name: "王小明", slug: "wang")
    agenda.speakers.build(name: "Alex Chen", slug: "alex-chen")
    agenda.tags.build(name: "遊戲設計")
    agenda.tags.build(name: "視覺")
    render_in_agenda(agenda)
  end

  # A session translated into another language, shown as "original → translation".
  def translated
    agenda = Agenda.new(subject: "Shipping a Console Port", language: "EN", translated_language: "ZH")
    agenda.speakers.build(name: "Alex Chen", slug: "alex-chen")
    render_in_agenda(agenda)
  end

  # A session with only a subject: no time, speakers, language or tags, so the subject is plain text.
  def subject_only
    render_in_agenda(Agenda.new(subject: "開幕"))
  end

  private

  def render_in_agenda(agenda)
    day = AgendaDay.new(label: "Day 1", date: Date.new(2026, 7, 16))
    agenda.room_id = 1
    day.times.build(label: "16:30 - 17:30").agendas << agenda
    render(AgendaComponent.new(day:, rooms: [ Room.new(id: 1, name: "101AD") ]))
  end
end
