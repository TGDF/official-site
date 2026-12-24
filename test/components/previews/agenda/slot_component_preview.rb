# frozen_string_literal: true

module Agenda
  # @logical_path molecules
  # @display theme front
  # @display max_width 20rem
  # One slot of the agenda, drawn the same on the front's day and in the admin's editor: its time,
  # its rooms below lg, and its session as the heading with speakers, language and tags, or a
  # break's title. A slot shorter than `compact_below` minutes shows only its time and heading; a
  # slot holding nothing yet shows only its time, as an empty place.
  #
  # - Level: Domain Molecule
  # - Kind: Domain
  # - Used in: `agenda/day_component`, `agenda/editor_component`
  class SlotComponentPreview < ViewComponent::Preview
    # A talk on the front's day, linked to its first speaker, with its translation and tags.
    # @param compact_below number
    def default(compact_below: nil)
      render(SlotComponent.new(slot: talk("09:30", "10:30"), rooms: "101AD, 101B", compact_below: compact_below.presence&.to_i))
    end

    # A break shows its title in the primary colour, with nothing below it.
    def titled
      render(SlotComponent.new(slot: slot("10:30", "11:00", title: "休息"), rooms: "101AD, 101B, 101C"))
    end

    # In the admin's grid a short slot keeps its time and heading, a long one shows everything, and
    # a slot holding nothing yet is an empty place.
    # @display theme admin
    # @param compact_below number
    def in_editor(compact_below: 30)
      render_with_template(locals: { compact_below: compact_below.presence&.to_i, short: talk("09:30", "09:45"),
                                     long: talk("10:00", "11:00"), empty: slot("11:00", "11:30") })
    end

    private

    def slot(starts_at, ends_at, title: nil)
      Day.new(label: "In-Person Day 1", date: Date.new(2026, 7, 15)).slots.build(starts_at:, ends_at:, title:)
    end

    def talk(starts_at, ends_at)
      slot(starts_at, ends_at).tap do |slot|
        session = slot.build_session(subject: "《紀念碑谷 3》：鑑往創新，打造現代續作", language: "ZH", translated_language: "EN")
        session.speakers.build(name: "範例講者", slug: "sample-speaker")
        session.tags.build(name: "遊戲設計")
      end
    end
  end
end
