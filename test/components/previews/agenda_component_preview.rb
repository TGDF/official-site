# frozen_string_literal: true

# @display theme front
class AgendaComponentPreview < ViewComponent::Preview
  def default
    day = AgendaDay.new(label: "Day 1", date: Date.new(2026, 7, 16))
    day.times.build(label: "09:00 - 09:30", single: true).agendas.build(subject: "Opening", language: "ZH")
    render(AgendaComponent.new(day:, rooms: [ Room.new(id: 1, name: "R0"), Room.new(id: 2, name: "R1") ]))
  end
end
