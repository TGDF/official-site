# frozen_string_literal: true

module Agenda
  # @display theme admin
  # One day of the agenda as the admin edits it: a column per room and a row per five minutes, so a
  # slot's height follows its length. A room's name and a slot open their forms in the editor's dialog.
  #
  # - Level: Element
  # - Kind: Domain
  # - Used in: app/views/admin/agendas/show.html.erb
  class EditorComponentPreview < ViewComponent::Preview
    # A day with a break over every room, a keynote over two rooms beside a short talk, and a slot
    # kept for later that shows only its time.
    def default
      day = Day.new(id: 1, label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      slot(day, "09:00", "09:30", 1..3, title: "報到")
      slot(day, "09:30", "10:20", 1..2, title: "開幕演講")
      slot(day, "09:30", "10:00", 3..3, title: "短講")
      slot(day, "10:30", "11:15", 2..2)
      render(EditorComponent.new(day:, rooms:, slots: day.slots, unscheduled: Session.where(slot_id: nil)))
    end

    private

    def rooms = %w[101AD 101B 101C].map.with_index(1) { |name, id| Room.new(id:, name:, order: id) }

    def slot(day, starts_at, ends_at, room_ids, title: nil)
      day.slots.build(id: day.slots.size + 1, starts_at:, ends_at:, title:).tap do |slot|
        room_ids.each { |room_id| slot.slot_rooms.build(room_id:) }
      end
    end
  end
end
