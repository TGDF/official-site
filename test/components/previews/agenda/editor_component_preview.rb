# frozen_string_literal: true

module Agenda
  # @logical_path organisms
  # @display theme admin
  # One day of the agenda as the admin edits it: a column per room and a row per five minutes, so a
  # slot's height follows its length. Each slot is the Agenda::Slot the front shows, opening its form
  # in the editor's dialog; one under an hour shows only its time and heading.
  #
  # - Level: Organism
  # - Kind: Domain
  # - Used in: app/views/admin/agendas/show.html.erb
  class EditorComponentPreview < ViewComponent::Preview
    # A day with a break over every room, an hour's keynote over two rooms with its speaker, language
    # and tag beside a short talk, and a slot kept for later that shows only its time.
    def default
      day = Day.new(id: 1, label: "In-Person Day 1", date: Date.new(2026, 7, 15))
      slot(day, "09:00", "09:30", 1..3, title: "報到")
      talk(slot(day, "09:30", "10:30", 1..2), "《紀念碑谷 3》：鑑往創新，打造現代續作")
      talk(slot(day, "09:30", "10:00", 3..3), "Shipping a Console Port")
      slot(day, "10:30", "11:15", 2..2)
      render(EditorComponent.new(day:, rooms:, slots: day.slots, unscheduled: Session.where(slot_id: nil)))
    end

    private

    def rooms = %w[101AD 101B 101C].map.with_index(1) { |name, id| Room.new(id:, name:, order: id) }

    def talk(slot, subject)
      slot.build_session(id: slot.id, subject:, language: "ZH", translated_language: "EN").tap do |session|
        session.speakers.build(name: "範例講者", slug: "sample-speaker")
        session.tags.build(name: "遊戲設計")
      end
    end

    def slot(day, starts_at, ends_at, room_ids, title: nil)
      day.slots.build(id: day.slots.size + 1, starts_at:, ends_at:, title:).tap do |slot|
        room_ids.each { |room_id| slot.slot_rooms.build(room_id:) }
      end
    end
  end
end
