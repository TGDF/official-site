# frozen_string_literal: true

# Rebuilds slots from the agenda's time rows: each scheduled session gets a slot
# with its own day, time range and rooms, and each scheduled break becomes a slot
# with only a title. The time rows and the sessions' arrangement columns are only
# read, so the old schedule keeps working beside the slots. It reads and writes
# tables directly, so models that hide the old columns cannot change what it sees.
#
# A session the rules cannot place fails the whole run and nothing is written.
module SlotBackfill
  class Unplaceable < StandardError; end

  # Once the schedule reads slots, admin edits them; rebuilding would discard those edits.
  class SlotsLive < StandardError; end

  # One scheduled session with the range and rooms it occupies, and the rule that
  # decided them.
  Placement = Data.define(:session_id, :site_id, :day_id, :time_id, :subject, :order, :starts_at, :ends_at, :rooms, :break, :rule) do
    def range = starts_at...ends_at
  end

  Slot = Data.define(:site_id, :day_id, :starts_at, :ends_at, :rooms, :session_id, :title, :placements)

  Result = Data.define(:placements, :slots, :unscheduled_ids)

  SlotRow = Class.new(ActiveRecord::Base) { self.table_name = "slots" }
  SlotRoomRow = Class.new(ActiveRecord::Base) { self.table_name = "slot_rooms" }
  SessionRow = Class.new(ActiveRecord::Base) { self.table_name = "sessions" }

  CLOCK = /\d{1,2}:\d{2}/

  class << self
    # Computes the slots without writing anything.
    def plan
      rooms = site_rooms
      rows = connection.select_all(<<~SQL).to_a
        SELECT s.id, s.site_id, s.subject, s."order", s.room_id, s.begin_at, s.end_at,
               t.id AS time_id, t.day_id, t.label, t.single,
               EXISTS (SELECT 1 FROM session_speakers ss WHERE ss.session_id = s.id) AS has_speaker
        FROM sessions s LEFT JOIN agenda_times t ON t.id = s.time_id
        ORDER BY s.id
      SQL
      scheduled, unscheduled = rows.partition { _1["time_id"] }
      placements = split_shared_rows(scheduled.map { place(_1, rooms) })
      slots = merge_breaks(placements)
      check(slots, rooms)
      Result.new(placements:, slots:, unscheduled_ids: unscheduled.map { _1["id"] })
    end

    # Replaces every slot with the planned ones; deleting a slot removes its rooms
    # and unschedules its session through the foreign keys.
    def run!
      raise SlotsLive, "the schedule reads slots (#{SlotSchedule::FLAG} is on); turn it off before rebuilding" if Flipper.enabled?(SlotSchedule::FLAG)

      result = plan
      ActiveRecord::Base.transaction do
        SlotRow.delete_all
        result.slots.each { write(_1) }
      end
      result
    end

    private

    def connection = ActiveRecord::Base.connection

    def site_rooms
      connection.select_all('SELECT id, site_id FROM rooms ORDER BY "order", id').to_a
                .group_by { _1["site_id"] }.transform_values { |list| list.map { _1["id"] } }
    end

    # Its own time wins; a time ending at or before its start takes the end of its
    # row's label (R3); a session without a time takes the label's range.
    def place(row, rooms)
      starts_at, ends_at = [ row["begin_at"], row["end_at"] ].map { minutes(_1.to_s[CLOCK]) }
      rule =
        if starts_at && ends_at && ends_at > starts_at then :own
        elsif starts_at && ends_at then ends_at = label_range(row).last
                                        :r3_end_from_label
        elsif starts_at || ends_at then raise Unplaceable, "session #{row['id']} has only one end of its time"
        else starts_at, ends_at = label_range(row)
             :label
        end
      raise Unplaceable, "session #{row['id']}'s time row has no day" unless row["day_id"]

      occupied = row["single"] ? rooms.fetch(row["site_id"], []) : [ row["room_id"] ].compact
      raise Unplaceable, "session #{row['id']} has no room" if occupied.empty?

      Placement.new(session_id: row["id"], site_id: row["site_id"], day_id: row["day_id"], time_id: row["time_id"],
                    subject: subject(row), order: row["order"], starts_at:, ends_at:, rooms: occupied,
                    break: !row["has_speaker"], rule:)
    end

    def label_range(row)
      clocks = row["label"].to_s.scan(CLOCK).last(2)
      raise Unplaceable, "session #{row['id']} needs a time, and its row's label #{row['label'].inspect} has none" if clocks.size < 2

      clocks.map { minutes(_1) }
    end

    def minutes(clock)
      return unless clock

      hours, mins = clock.split(":").map(&:to_i)
      (hours * 60) + mins
    end

    # Selected rows carry jsonb as its text.
    def subject(row) = JSON.parse(row["subject"] || "{}")

    # R1: sessions sharing a row and rooms without their own time split what the
    # others leave free, in display order.
    def split_shared_rows(placements)
      placements.group_by { [ _1.time_id, _1.rooms ] }.each_value.flat_map do |list|
        owned, guessed = list.partition { _1.rule != :label }
        next list if guessed.empty? || (guessed.one? && owned.none? { overlap?(_1.range, guessed.first.range) })

        guessed = guessed.sort_by { [ _1.order, _1.session_id ] }
        free = guessed.first.range.reject { |minute| owned.any? { _1.range.cover?(minute) } }
        ids = list.map(&:session_id)
        raise Unplaceable, "sessions #{ids} leave free time in pieces" unless free.each_cons(2).all? { _2 == _1 + 1 }
        raise Unplaceable, "sessions #{ids} cannot split #{free.size} minutes equally" unless (free.size % guessed.size).zero?

        step = free.size / guessed.size
        owned + guessed.each_with_index.map do |placement, index|
          placement.with(starts_at: free[index * step], ends_at: free[index * step] + step, rule: :r1_split)
        end
      end
    end

    # R2: a break becomes a slot with only its title. R4: breaks in one row with the
    # same time and the same title in the default locale become one slot over all
    # their rooms, keeping every translation any of them has.
    def merge_breaks(placements)
      placements.group_by { _1.break ? [ _1.time_id, _1.subject[I18n.default_locale.to_s], _1.starts_at, _1.ends_at ] : _1.session_id }.map do |_, list|
        first = list.first
        Slot.new(site_id: first.site_id, day_id: first.day_id, starts_at: first.starts_at, ends_at: first.ends_at,
                 rooms: list.flat_map(&:rooms).uniq, session_id: (first.session_id unless first.break),
                 title: (list.map(&:subject).reduce { |kept, other| other.merge(kept) } if first.break), placements: list)
      end
    end

    # The database refuses a backwards range or an overlap too; checking first names
    # the sessions involved. Rooms must sit side by side in their year's order.
    def check(slots, rooms)
      slots.each do |slot|
        ids = slot.placements.map(&:session_id)
        raise Unplaceable, "sessions #{ids} end before they start" unless slot.ends_at > slot.starts_at

        positions = slot.rooms.map { rooms.fetch(slot.site_id, []).index(_1) }
        raise Unplaceable, "sessions #{ids} use a room of another year" if positions.include?(nil)
        raise Unplaceable, "sessions #{ids} use rooms that are not side by side" unless positions.sort.each_cons(2).all? { _2 == _1 + 1 }
      end
      slots.group_by(&:day_id).each_value do |day|
        day.combination(2).each do |a, b|
          next unless a.rooms.intersect?(b.rooms) && overlap?(a.starts_at...a.ends_at, b.starts_at...b.ends_at)

          raise Unplaceable, "sessions #{a.placements.map(&:session_id)} and #{b.placements.map(&:session_id)} share a room at once"
        end
      end
    end

    def overlap?(a, b) = a.begin < b.end && b.begin < a.end

    def write(slot)
      times = { day_id: slot.day_id, starts_at: clock(slot.starts_at), ends_at: clock(slot.ends_at) }
      slot_id = SlotRow.create!(site_id: slot.site_id, title: slot.title || {}, **times).id
      SlotRoomRow.insert_all!(slot.rooms.map { { site_id: slot.site_id, slot_id:, room_id: _1, **times } })
      SessionRow.where(id: slot.session_id).update_all(slot_id:) if slot.session_id
    end

    def clock(minutes) = format("%<hours>02d:%<minutes>02d", hours: minutes / 60, minutes: minutes % 60)
  end
end
