# frozen_string_literal: true

require "test_helper"

class SlotBackfillTest < ActiveSupport::TestCase
  setup do
    sessions(:keynote).update_columns(time_id: nil)
    @row = agenda_times(:opening)
    @first = Room.create!(name: "R1", order: 1)
    @second = Room.create!(name: "R2", order: 2)
  end

  test "places a session at its own time in its room" do
    talk = schedule("Talk", room: @first, begin_at: "2026-07-16 09:05", end_at: "09:25")

    SlotBackfill.run!

    assert_equal [ "09:05", "09:25", [ @first.id ] ], placed(talk)
  end

  test "places a session without its own time over its row's label" do
    talk = schedule("Talk", room: @first)

    SlotBackfill.run!

    assert_equal [ "09:00", "09:30", [ @first.id ] ], placed(talk)
  end

  test "places a session in a row spanning the year over every room" do
    @row.update!(single: true)
    talk = schedule("Keynote")

    SlotBackfill.run!

    assert_equal [ "09:00", "09:30", Room.pluck(:id) ], placed(talk)
  end

  test "splits a row's time equally between sessions without their own, in display order" do
    later = schedule("Later", room: @first, order: 2)
    earlier = schedule("Earlier", room: @first, order: 1)

    SlotBackfill.run!

    assert_equal [ [ "09:00", "09:15", [ @first.id ] ], [ "09:15", "09:30", [ @first.id ] ] ], [ placed(earlier), placed(later) ]
  end

  test "gives a session without its own time what the others in its room leave free" do
    schedule("Timed", room: @first, begin_at: "09:00", end_at: "09:10")
    rest = schedule("Rest", room: @first)

    SlotBackfill.run!

    assert_equal [ "09:10", "09:30", [ @first.id ] ], placed(rest)
  end

  test "turns a break into a slot with only its title" do
    lunch = schedule("午餐", room: @first, speaker: false)

    SlotBackfill.run!

    assert_nil lunch.reload.slot_id
    assert_equal [ [ { "zh-TW" => "午餐" }, "09:00", "09:30" ] ], slots.map { [ JSON.parse(_1["title"]), _1["starts_at"], _1["ends_at"] ] }
  end

  test "ends a session ending before its start where its row's label ends" do
    talk = schedule("Talk", room: @first, begin_at: "09:10", end_at: "09:10")

    SlotBackfill.run!

    assert_equal [ "09:10", "09:30", [ @first.id ] ], placed(talk)
  end

  test "merges breaks of one row with the same title into one slot over their rooms" do
    schedule("休息", room: @first, speaker: false)
    schedule({ "zh-TW" => "休息", "en" => "Break" }, room: @second, speaker: false)

    SlotBackfill.run!

    assert_equal 1, slots.size
    assert_equal({ "zh-TW" => "休息", "en" => "Break" }, JSON.parse(slots.first["title"]))
    assert_equal [ @first.id, @second.id ], rooms_of(slots.first["id"])
  end

  test "leaves a session outside every row unscheduled" do
    SlotBackfill.run!

    assert_nil sessions(:keynote).reload.slot_id
    assert_equal [ sessions(:keynote).id ], SlotBackfill.plan.unscheduled_ids
  end

  test "rebuilds the same slots when run again" do
    talk = schedule("Talk", room: @first)
    SlotBackfill.run!

    SlotBackfill.run!

    assert_equal 1, slots.size
    assert_equal [ "09:00", "09:30", [ @first.id ] ], placed(talk)
  end

  test "leaves the old arrangement as it was" do
    talk = schedule("Talk", room: @first, begin_at: "2026-07-16 09:05", end_at: "09:25")
    before = talk.reload.attributes.slice("time_id", "room_id", "begin_at", "end_at", "order")

    SlotBackfill.run!

    assert_equal before, talk.reload.attributes.slice("time_id", "room_id", "begin_at", "end_at", "order")
  end

  test "refuses a session it cannot place and keeps the slots it had" do
    talk = schedule("Talk", room: @first)
    SlotBackfill.run!
    @row.update!(label: "Day 1")

    error = assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.run! }

    assert_includes error.message, "session #{talk.id}"
    assert_equal [ "09:00", "09:30", [ @first.id ] ], placed(talk)
  end

  test "keeps the slots it had when writing fails midway" do
    talk = schedule("Talk", room: @first)
    SlotBackfill.run!

    while_writing_fails { assert_raises(ActiveRecord::StatementInvalid) { SlotBackfill.run! } }

    assert_equal [ "09:00", "09:30", [ @first.id ] ], placed(talk)
  end

  test "refuses sessions whose shared time cannot split equally" do
    @row.update!(label: "Day 1 - 09:00 - 09:07")
    schedule("One", room: @first)
    schedule("Two", room: @first)

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses sessions whose shared time is left in pieces" do
    schedule("Middle", room: @first, begin_at: "09:10", end_at: "09:20")
    schedule("One", room: @first)
    schedule("Two", room: @first)

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses a row whose label ends before it starts" do
    @row.update!(label: "Day 1 - 09:30 - 09:00")
    schedule("Talk", room: @first)

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses a row without a day" do
    @row.update_columns(day_id: nil)
    schedule("Talk", room: @first)

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses a room of another year" do
    other = ActsAsTenant.with_tenant(sites(:other)) { Room.create!(name: "Other", order: 1) }
    schedule("Talk").update_columns(room_id: other.id)

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses to rebuild once the schedule reads slots" do
    talk = schedule("Talk", room: @first)
    SlotBackfill.run!
    Flipper.enable(SlotSchedule::FLAG)

    assert_raises(SlotBackfill::SlotsLive) { SlotBackfill.run! }
    assert_equal [ "09:00", "09:30", [ @first.id ] ], placed(talk)
  end

  test "refuses a session with only one end of its own time" do
    schedule("Talk", room: @first, begin_at: "09:10")

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses a session without a room" do
    schedule("Talk")

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses breaks merged over rooms that are not side by side" do
    third = Room.create!(name: "R3", order: 3)
    schedule("休息", room: @first, speaker: false)
    schedule("休息", room: third, speaker: false)

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  test "refuses two sessions in one room at once" do
    schedule("One", room: @first, begin_at: "09:00", end_at: "09:20")
    schedule("Two", room: @first, begin_at: "09:10", end_at: "09:30")

    assert_raises(SlotBackfill::Unplaceable) { SlotBackfill.plan }
  end

  private

  def schedule(subject, room: nil, begin_at: nil, end_at: nil, order: 0, speaker: true)
    subject = { "zh-TW" => subject } if subject.is_a?(String)
    # Old rows were written before the arrangement was validated, so they skip it too.
    Session.create!(subject: "-", description: "-", time: @row, room:, order:).tap do |session|
      session.update_columns(subject:, begin_at:, end_at:)
      SessionSpeaker.create!(session:, speaker: speakers(:speaker)) if speaker
    end
  end

  # A failure the plan cannot foresee, such as a lost connection, after the old slots are deleted.
  def while_writing_fails
    write = SlotBackfill.method(:write)
    SlotBackfill.define_singleton_method(:write) { |_slot| raise ActiveRecord::StatementInvalid, "lost connection" }
    yield
  ensure
    SlotBackfill.singleton_class.send(:remove_method, :write)
    SlotBackfill.define_singleton_method(:write, write)
    SlotBackfill.singleton_class.send(:private, :write)
  end

  def slots
    ActiveRecord::Base.connection.select_all(<<~SQL).to_a
      SELECT id, title, to_char(starts_at, 'HH24:MI') AS starts_at, to_char(ends_at, 'HH24:MI') AS ends_at FROM slots ORDER BY id
    SQL
  end

  def placed(session)
    slot = slots.find { _1["id"] == session.reload.slot_id }
    [ slot["starts_at"], slot["ends_at"], rooms_of(slot["id"]) ]
  end

  def rooms_of(slot_id)
    ActiveRecord::Base.connection.select_values(<<~SQL)
      SELECT room_id FROM slot_rooms JOIN rooms ON rooms.id = room_id WHERE slot_id = #{slot_id.to_i} ORDER BY rooms."order"
    SQL
  end
end
