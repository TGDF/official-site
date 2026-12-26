# frozen_string_literal: true

module Agenda
  # One day of the agenda as a grid from lg: a column per room in order, a row between each
  # pair of consecutive start or end times, and each slot spanning its time and its
  # rooms. Placement comes from the data, so it is an inline style rather than a class.
  # Below lg the grid becomes a list in start order, in a section per start time whose
  # heading, a ribbon, stays below the site header while the section scrolls by; a break alone shares its
  # line. Each slot names its time and its rooms, unless it holds every room, so the grid has no headings of its own. Only slots that show something appear.
  #
  # The day carries what its scripts read: each slot's times and rooms, for marking the slots running
  # now (`agenda-now`) and for showing one room's (`agenda-filter`).
  class DayComponent < ViewComponent::Base
    include LooksHelper

    # The forum takes place in Taipei, so slot times are its wall-clock times.
    TIME_ZONE = "Asia/Taipei"
    ALL_ROOMS = "all"

    with_collection_parameter :day

    def initialize(day:, rooms:, **html)
      super()
      @day = day
      @rooms = rooms
      @html = html
    end

    def slots
      @slots ||= @day.slots.select(&:heading)
                     .sort_by { |slot| [ slot.starts_at, columns(slot).min || 0 ] }
    end

    # Every start and end of the day's slots, in order: row n runs from the nth to the next.
    def boundaries = @boundaries ||= slots.flat_map { |slot| [ slot.starts_at, slot.ends_at ] }.uniq.sort

    # `agenda-filter` narrows the rooms it hides through --agenda-columns.
    def grid_style = "grid-template-columns: var(--agenda-columns, repeat(#{@rooms.size}, minmax(0, 1fr)))"

    def placement(slot)
      span = columns(slot)
      "grid-row: #{row(slot.starts_at)} / #{row(slot.ends_at)}; grid-column: #{span.min + 1} / #{span.max + 2}"
    end

    # A slot over every room of the day names none: it is the whole venue's, shown whichever room is picked.
    def room_names(slot) = rooms_of(slot)&.map(&:name)&.join(", ")

    def room_ids(slot) = rooms_of(slot)&.map(&:id)&.join(" ")

    # A session over every room of the day is the one everybody attends.
    def featured?(slot) = @rooms.size > 1 && slot.session.present? && rooms_of(slot).nil?

    def row(time) = boundaries.index(time) + 1

    # A break alone at its start time fits on that time's line.
    def line?(slots) = slots.one? && slots.first.session.nil?

    def clock(time) = time.strftime("%H:%M")

    private

    def rooms_of(slot)
      rooms = @rooms.select { |room| slot.room_ids.include?(room.id) }
      rooms if rooms.size < @rooms.size
    end

    def columns(slot) = slot.room_ids.filter_map { |id| @rooms.index { |room| room.id == id } }
  end
end
