# frozen_string_literal: true

module Agenda
  # @logical_path molecules
  # @display theme front
  # @display max_width 20rem
  # One slot of the agenda, on the front's day and in the admin's editor. The front draws a session
  # as a card with its rooms on a ribbon, then its heading, speakers, interpretation and tags, and a
  # break as a ruled line. On a day it names its time only where its row does not. A slot shorter than `compact_below` minutes shows only its time and heading; a
  # slot holding nothing yet shows only its time, as an empty place.
  #
  # - Level: Domain Molecule
  # - Kind: Domain
  # - Used in: `agenda/day_component`, `agenda/editor_component`
  class SlotComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A talk on the front's day, linked to its first speaker, with its translation and tags.
    # @param compact_below number
    def default(compact_below: nil)
      render(SlotComponent.new(slot: talk("09:30", "10:30"), rooms: "101AD, 101B", compact_below: compact_below.presence&.to_i))
    end

    # A session every room attends shows its first speaker beside it.
    # @display max_width 60rem
    def featured
      keynote = talk("09:30", "10:30")
      with_image(keynote.session.speakers.first, :avatar)
      render(SlotComponent.new(slot: keynote, featured: true))
    end

    # A session whose speakers, or whole content, are not announced yet.
    # @param tba select [speakers, session]
    def tba(tba: :speakers)
      render(SlotComponent.new(slot: talk("09:30", "10:30"), rooms: "101AD, 101B", tba: tba.to_sym))
    end

    # Now running: the ribbon and the corner turn to the secondary colour, and a break says so.
    def running
      render_with_template(locals: { talk: talk("09:30", "10:30"), rest: slot("10:30", "11:00", title: "休息") })
    end

    # A break shows its time and title between two rules.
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
        session.speakers.build(name: "範例講者", title: "範例工作室 遊戲設計師", slug: "sample-speaker")
        session.tags.build(name: "遊戲設計")
      end
    end
  end
end
