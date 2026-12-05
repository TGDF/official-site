# frozen_string_literal: true

module Agenda
  # One day of the agenda as the admin edits it: a column per room in order and a row per five
  # minutes, so a slot's height follows its length and a time is a place on the grid. The day shows
  # from 09:00 to 18:00, widened to the whole hours its slots reach.
  #
  # A room's name and a slot open their forms in the editor's dialog; the agenda-editor controller
  # draws the time scale's lines and turns a drag over the rooms into a new slot's form.
  class EditorComponent < ViewComponent::Base
    STEP = 5
    OPENS = 9 * 60
    CLOSES = 18 * 60
    SCALES = [ 5, 10, 15, 30 ].freeze
    DEFAULT_SCALE = 15
    FRAME = "agenda_dialog"

    def initialize(day:, rooms:, slots:)
      super()
      @day = day
      @rooms = rooms
      @slots = slots
    end

    # The first and last minute of the day shown, on whole hours.
    def first_minute = @first_minute ||= ([ OPENS ] + @slots.map { |slot| minutes(slot.starts_at) }).min / 60 * 60

    def last_minute = @last_minute ||= ([ CLOSES ] + @slots.map { |slot| minutes(slot.ends_at) }).max.then { |minute| (minute + 59) / 60 * 60 }

    def marks = (first_minute...last_minute).step(STEP)

    def hours = (first_minute...last_minute).step(60)

    def row(minute) = ((minute - first_minute) / STEP) + 2

    def grid_style
      "grid-template-columns: 4rem repeat(#{@rooms.size}, minmax(8rem, 1fr)) auto; " \
        "grid-template-rows: auto repeat(#{(last_minute - first_minute) / STEP}, 0.75rem)"
    end

    def lane_style(column) = "grid-row: 2 / -1; grid-column: #{column}"

    def line_style(minute) = "grid-row: #{row(minute)}; grid-column: 2 / #{@rooms.size + 2}"

    def hour_style(minute) = "grid-row: #{row(minute)} / span #{60 / STEP}; grid-column: 1"

    def placement(slot)
      columns = slot.room_ids.filter_map { |id| @rooms.index { |room| room.id == id } }
      "grid-row: #{row(minutes(slot.starts_at))} / #{row(minutes(slot.ends_at))}; " \
        "grid-column: #{columns.min + 2} / #{columns.max + 3}"
    end

    def clock(minute) = format("%<hour>02d:%<minute>02d", hour: minute / 60, minute: minute % 60)

    private

    def minutes(time) = (time.hour * 60) + time.min
  end
end
