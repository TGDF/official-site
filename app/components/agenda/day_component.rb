# frozen_string_literal: true

module Agenda
  # One day of the agenda as a grid from lg: a column of start times, then one per room in order, a row between each
  # pair of consecutive start or end times, and each slot spanning its time and its
  # rooms. Placement comes from the data, so it is an inline style rather than a class.
  # Below lg the grid becomes a list in start order, in a section per start time whose
  # heading, a ribbon, stays below the site header while the section scrolls by; a break alone shares its
  # line. The column names periods: slots that overlap make one, from the first start to the last end, and
  # a slot shorter than its period names its own time. Each slot names its rooms, so the rooms have no
  # headings of their own. Only slots that show something appear.
  #
  # `tba:` is what every slot keeps back while it is to be announced, as its `:speakers`.
  #
  # The day carries what its scripts read: each slot's times, for marking the slots running now
  # (`agenda-now`), and its rooms with its session's languages and tags, for showing what a visitor
  # picked (`agenda-filter`). A break has neither languages nor tags. A session has a star, which keeps it
  # among the visitor's favourites (`agenda-favorites`), and an anchor the list of those leads to.
  class DayComponent < ViewComponent::Base
    include LooksHelper

    # The forum takes place in Taipei, so slot times are its wall-clock times.
    TIME_ZONE = "Asia/Taipei"

    with_collection_parameter :day

    def initialize(day:, rooms:, tba: nil, **html)
      super()
      @day = day
      @rooms = rooms
      @tba = tba
      @html = html
    end

    def slots
      @slots ||= @day.slots.select(&:heading)
                     .sort_by { |slot| [ slot.starts_at, columns(slot).min || 0 ] }
    end

    # Every start and end of the day's slots, in order: row n runs from the nth to the next.
    def boundaries = @boundaries ||= slots.flat_map { |slot| [ slot.starts_at, slot.ends_at ] }.uniq.sort

    # `agenda-filter` narrows the rooms it hides through --agenda-columns, and closes the gaps they leave
    # through --agenda-gap, which the column of start times then takes in.
    def grid_style
      "column-gap: var(--agenda-gap, 1rem); " \
        "grid-template-columns: calc(7rem - var(--agenda-gap, 1rem)) var(--agenda-columns, repeat(#{@rooms.size}, minmax(0, 1fr)))"
    end

    def placement(slot)
      span = columns(slot)
      "grid-row: #{row(slot.starts_at)} / #{row(slot.ends_at)}; grid-column: #{span.min + 2} / #{span.max + 3}"
    end

    def start_placement(slots) = "grid-row: #{row(slots.first.starts_at)}; grid-column: 1"

    # The day's periods, each a range of time no slot crosses the edge of.
    def periods
      @periods ||= slots.each_with_object([]) do |slot, periods|
        if periods.any? && slot.starts_at < periods.last.end
          periods[-1] = periods.last.begin..[ periods.last.end, slot.ends_at ].max
        else
          periods << (slot.starts_at..slot.ends_at)
        end
      end
    end

    # The period opening at a start time; other start times fall inside one.
    def period_from(starts_at) = periods.find { |period| period.begin == starts_at }

    def fills_period?(slot) = periods.include?(slot.starts_at..slot.ends_at)

    # A slot over every room of the day names none: it is the whole venue's, shown whichever rooms are
    # picked. Where the venue is one room, its sessions name that.
    def room_names(slot)
      rooms = rooms_of(slot) || (@rooms if @rooms.one? && slot.session)
      rooms&.map(&:name)&.join(", ")
    end

    def room_ids(slot) = rooms_of(slot)&.map(&:id)&.join(" ")

    def anchor(slot) = ("session-#{slot.session.id}" if slot.session)

    def topics(slot)
      return {} unless slot.session

      { session: slot.session.id, languages: slot.session.spoken_languages.join(" "), tags: slot.session.tags.map(&:id).join(" ") }
    end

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
