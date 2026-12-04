# frozen_string_literal: true

module Agenda
  # @display theme front
  # One day of the agenda as a grid: a column per room, a row between consecutive start or end
  # times, each slot spanning its time and rooms. Below lg it lists the slots by start time.
  #
  # - Level: Element
  # - Kind: Domain
  # - Used in: app/views/agendas/show.html.erb, app/views/admin/slots/index.html.erb
  class DayComponentPreview < ViewComponent::Preview
    # A day with a break over every room, a keynote over two rooms beside a short talk, and a
    # talk of its own length.
    def default
      day = Day.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      slot(day, "09:00", "09:30", 1..3, title: "報到")
      slot(day, "09:30", "10:30", 1..2, subject: "《紀念碑谷 3》：鑑往創新，打造現代續作")
      slot(day, "09:30", "10:00", 3..3, subject: "Shipping a Console Port", language: "EN")
      slot(day, "10:00", "11:00", 3..3, subject: "從概念設計到虛幻引擎，在前期階段探索遊戲視覺的可能性")
      slot(day, "10:30", "11:00", 1..2, title: "休息")
      render(DayComponent.new(day:, rooms:))
    end

    # The admin agenda: every slot links to its form, and a slot kept for later shows its day and time.
    def editable
      day = Day.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      slot(day, "09:00", "09:30", 1..3, title: "報到")
      slot(day, "09:30", "10:30", 1..1)
      render(DayComponent.new(day:, rooms:, editable: true))
    end

    private

    def rooms = %w[101AD 101B 101C].map.with_index(1) { |name, id| Room.new(id:, name:, order: id) }

    def slot(day, starts_at, ends_at, room_ids, title: nil, **session)
      day.slots.build(id: day.slots.size + 1, starts_at:, ends_at:, title:).tap do |slot|
        room_ids.each { |room_id| slot.slot_rooms.build(room_id:) }
        slot.build_session(language: "ZH", **session) if session.any?
      end
    end
  end
end
