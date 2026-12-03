# frozen_string_literal: true

# @display theme front
# One day of the agenda: its date, a header of rooms, and a row per time slot.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/agendas/show.html.erb
class AgendaComponentPreview < ViewComponent::Preview
  # A day with a slot shared by every room and a slot with a session per room.
  def default
    day = AgendaDay.new(label: "Day 1", date: Date.new(2026, 7, 16))
    day.times.build(label: "09:00 - 09:30", single: true).agendas.build(subject: "開幕", language: "ZH")
    slot = day.times.build(label: "09:30 - 10:30")
    slot.agendas.build(subject: "八點檔 IP 的遊戲化路徑", room_id: 1, language: "ZH")
    slot.agendas.build(subject: "Shipping a Console Port", room_id: 2, language: "EN")
    render(AgendaComponent.new(day:, rooms:))
  end

  # A day without any time slot yet: only its date and the room header.
  def empty
    render(AgendaComponent.new(day: AgendaDay.new(label: "Day 2", date: Date.new(2026, 7, 17)), rooms:))
  end

  private

  def rooms
    [ Room.new(id: 1, name: "R0"), Room.new(id: 2, name: "R1") ]
  end
end
