# frozen_string_literal: true

module Agenda
  # One day of the agenda as a grid: a column per room in order, a row between each
  # pair of consecutive start or end times, and each slot spanning its time and its
  # rooms. Placement comes from the data, so it is an inline style rather than a class.
  # Below lg the grid becomes a list in start order, in a section per start time whose
  # heading stays below the site header while the section scrolls by; each slot names its rooms unless
  # it holds every room. Only slots that show something appear.
  class DayComponent < ViewComponent::Base
    include LooksHelper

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

    def grid_style = "grid-template-columns: auto repeat(#{@rooms.size}, minmax(0, 1fr))"

    def placement(slot)
      span = columns(slot)
      "grid-row: #{row(slot.starts_at)} / #{row(slot.ends_at)}; grid-column: #{span.min + 2} / #{span.max + 3}"
    end

    # A slot over every room of the day names none: it is the whole venue's.
    def room_names(slot)
      rooms = @rooms.select { |room| slot.room_ids.include?(room.id) }
      rooms.map(&:name).join(", ") if rooms.size < @rooms.size
    end

    def row(time) = boundaries.index(time) + 2

    def clock(time) = time.strftime("%H:%M")

    private

    def columns(slot) = slot.room_ids.filter_map { |id| @rooms.index { |room| room.id == id } }
  end
end
