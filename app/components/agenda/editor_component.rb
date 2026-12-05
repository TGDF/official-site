# frozen_string_literal: true

module Agenda
  # One day of the agenda as the admin edits it: a column per room in order and a row per five
  # minutes, so a slot's height follows its length and a time is a place on the grid. The day shows
  # from 09:00 to 18:00, widened to the whole hours its slots reach.
  #
  # A room's name and a slot open their forms in the editor's dialog. The agenda-editor controller
  # draws the time scale's lines and turns drags into changes: over the rooms into a new slot's form,
  # a slot to move or resize it, a session from the unscheduled ones into a slot, and a room's name
  # to reorder the rooms. Each change is sent through the writer form into the dialog's frame, so a
  # save redraws the editor and a refused one opens its form with the reason.
  class EditorComponent < ViewComponent::Base
    STEP = 5
    OPENS = 9 * 60
    CLOSES = 18 * 60
    SCALES = [ 5, 10, 15, 30 ].freeze
    DEFAULT_SCALE = 15
    FRAME = "agenda_dialog"
    # What a dragged slot, session or room shows: it fades, and the pointer says whether letting go
    # there changes anything.
    DRAGGED = "touch-none data-moving:cursor-grabbing data-moving:opacity-40 data-refused:cursor-not-allowed"
    # A slot's resize handles show on hover, inside its border, so a press on the border moves the slot;
    # a moving slot hides them.
    EDGE = "absolute rounded-full bg-primary opacity-0 group-hover:opacity-100 group-data-moving:hidden"

    def initialize(day:, rooms:, slots:, unscheduled:)
      super()
      @day = day
      @rooms = rooms
      @slots = slots
      @unscheduled = unscheduled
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
      lanes = lanes(slot)
      "grid-row: #{row(minutes(slot.starts_at))} / #{row(minutes(slot.ends_at))}; " \
        "grid-column: #{lanes.first + 2} / #{lanes.last + 3}"
    end

    # The form the controller fills in and sends for each change; it carries the method and the
    # authenticity token, and answers into the dialog's frame.
    def writer = form_tag("", method: :patch, hidden: true, data: { agenda_editor_target: "writer", turbo_frame: FRAME }) { "" }

    # What the controller needs to move or resize a slot: its time and the lanes it spans.
    def slot_data(slot)
      lanes = lanes(slot)
      { agenda_editor_target: "slot", update_url: admin_slot_path(slot), session_id: slot.session_id,
        starts_at: minutes(slot.starts_at), ends_at: minutes(slot.ends_at), lane: lanes.first, span: lanes.count }
    end

    def clock(minute) = format("%<hour>02d:%<minute>02d", hour: minute / 60, minute: minute % 60)

    private

    def minutes(time) = (time.hour * 60) + time.min

    # The lanes, counted from zero, of the rooms a slot occupies.
    def lanes(slot) = slot.room_ids.filter_map { |id| @rooms.index { |room| room.id == id } }.minmax.then { |first, last| first..last }
  end
end
