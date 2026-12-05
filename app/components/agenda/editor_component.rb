# frozen_string_literal: true

module Agenda
  # One day of the agenda as the admin edits it: a column per room in order and a row per five
  # minutes, so a slot's height follows its length and a time is a place on the grid. The day shows
  # from 09:00 to 18:00, widened to the whole hours its slots reach.
  #
  # The markup is the <agenda-editor> element's parts (app/assets/javascripts/elements): it moves
  # sessions, rooms and slots, by pointer and by keyboard, and reports each change; the agenda-editor
  # controller saves it through the writer form into the dialog's frame, so a save redraws the editor
  # and a refused one opens its form with the reason. A room's pencil and a slot's link open their
  # forms in that dialog.
  class EditorComponent < ViewComponent::Base
    STEP = 5
    OPENS = 9 * 60
    CLOSES = 18 * 60
    SCALES = [ 5, 10, 15, 30 ].freeze
    DEFAULT_SCALE = 15
    FRAME = "agenda_dialog"
    # A row is 0.75rem per STEP, so a slot under an hour is too short for its speakers, language and
    # tags and shows only its time and heading.
    COMPACT_BELOW = 60
    # How a part moves under the pointer; how it looks while it moves comes from `Ui::States`.
    # A room's name follows the pointer while it is dragged; the others make room around it.
    REORDERING = "cursor-grab touch-none data-dragging:relative data-dragging:translate-x-(--drag-x) data-dragging:cursor-grabbing"
    # A dragged slot leaves the grid's rows and columns and takes the box the drag gives it.
    RESIZING = "touch-none data-resizing:absolute data-resizing:m-0 data-resizing:top-(--resize-y) data-resizing:left-(--resize-x) " \
               "data-resizing:h-(--resize-height) data-resizing:w-(--resize-width) data-resizing:cursor-grabbing"
    # A carried session: picked up from the keyboard it shows as selected; dragged, a copy follows the pointer.
    CARRYING = "block cursor-grab touch-none select-none #{Ui::States::HOVER} #{Ui::States::SELECTED} #{Ui::States::CARRIED} #{Ui::States::FOCUS}".freeze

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

    # A slot's place as the element reads it: its first lane, how many it spans, and its minutes.
    def slot_place(slot)
      lanes = lanes(slot)
      { lane: lanes.first, span: lanes.count, "starts-at": minutes(slot.starts_at), "ends-at": minutes(slot.ends_at) }
    end

    # A slot's grid area, as the custom properties its classes read.
    def area(slot)
      lanes = lanes(slot)
      "--row: #{row(minutes(slot.starts_at))} / #{row(minutes(slot.ends_at))}; --column: #{lanes.first + 2} / #{lanes.last + 3}"
    end

    # An unscheduled session, carried to a slot; in its slot, a session is the slot's heading.
    def session_item(session)
      render(Ui::CardComponent.new(variant: :raised, padding: :none, tag: "agenda-session", id: dom_id(session), value: session.id,
                                   class: "px-2 py-1 #{CARRYING}")) do
        render(Ui::TextComponent.new(tone: :default, role: :caption)) { session.subject }
      end
    end

    # A slot drawn by Agenda::Slot as the editor's part: its time and heading open its form, and its
    # place on the grid is what the element reads and moves.
    def slot_item(slot, &)
      render(Agenda::SlotComponent.new(slot:, compact_below: COMPACT_BELOW, tag: "agenda-slot",
                                       link: { href: edit_admin_slot_path(slot), draggable: false, data: { turbo_frame: FRAME } },
                                       id: dom_id(slot), value: slot.id, session: slot.session_id, **slot_place(slot), style: area(slot),
                                       data: { update_url: admin_slot_path(slot) },
                                       class: "relative col-(--column) row-(--row) m-px overflow-hidden #{RESIZING} #{Ui::States::MOVED}"), &)
    end

    # The form the controller fills in and sends for each change; it carries the method and the
    # authenticity token, and answers into the dialog's frame.
    def writer = form_tag("", method: :patch, hidden: true, data: { agenda_editor_target: "writer", turbo_frame: FRAME }) { "" }

    def clock(minute) = format("%<hour>02d:%<minute>02d", hour: minute / 60, minute: minute % 60)

    private

    def minutes(time) = (time.hour * 60) + time.min

    # The lanes, counted from zero, of the rooms a slot occupies.
    def lanes(slot) = slot.room_ids.filter_map { |id| @rooms.index { |room| room.id == id } }.minmax.then { |first, last| first..last }
  end
end
