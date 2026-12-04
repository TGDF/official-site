# frozen_string_literal: true

require "test_helper"

class SlotTest < ActiveSupport::TestCase
  setup do
    @day = days(:day_one)
    @first, @second, @third = [ 1, 2, 3 ].map { |order| Room.create!(name: "R#{order}", order:) }
  end

  test "occupies its rooms with a copy of its day and time" do
    slot = place("10:00", "11:00", @first, @second)

    assert_equal [ [ @day.id, "10:00", "11:00" ] ] * 2,
                 slot.slot_rooms.map { [ _1.day_id, _1.starts_at.strftime("%H:%M"), _1.ends_at.strftime("%H:%M") ] }
  end

  test "moves its rooms' copy along with its time" do
    slot = place("10:00", "11:00", @first)

    slot.update!(starts_at: "14:00", ends_at: "15:00")

    assert_equal "14:00", slot.slot_rooms.reload.first.starts_at.strftime("%H:%M")
  end

  test "requires a room" do
    assert_error :room_ids, :blank, build("10:00", "11:00")
  end

  test "requires rooms side by side" do
    assert_error :room_ids, :not_side_by_side, build("10:00", "11:00", @first, @third)
  end

  test "requires an end after its start" do
    assert_error :ends_at, :after_start, build("11:00", "10:00", @first)
  end

  test "refuses a room another slot holds at the time, naming that slot" do
    place("10:00", "11:00", @first, title: "午休")
    slot = build("10:30", "11:30", @first, @second)

    assert_not slot.valid?
    assert_equal [ "衝突：R1 在 7/16 10:00–11:00 已經安排了「午休」" ], slot.errors[:room_ids]
  end

  test "allows a slot starting when another in its room ends" do
    place("10:00", "11:00", @first)

    assert build("11:00", "12:00", @first).valid?
  end

  test "allows the same time in another room" do
    place("10:00", "11:00", @first)

    assert build("10:00", "11:00", @second).valid?
  end

  test "moves to a room another slot holds at its old time only" do
    place("10:00", "11:00", @second)
    slot = place("12:00", "13:00", @first)

    assert slot.update(room_ids: [ @second.id ], starts_at: "13:00", ends_at: "14:00")
    assert_equal [ @second.id ], slot.slot_rooms.reload.map(&:room_id)
  end

  test "reports a room taken between its check and its write" do
    place("10:00", "11:00", @first)
    slot = build("10:30", "11:30", @first)

    assert_not slot.save(validate: false)
    assert slot.errors.added?(:room_ids, :taken_meanwhile)
    assert_equal 1, Slot.count
  end

  test "holds the session it is given" do
    talk = sessions(:keynote)

    slot = place("10:00", "11:00", @first, session_id: talk.id)

    assert_equal slot, talk.reload.slot
  end

  test "lets go of its session when given none" do
    talk = sessions(:keynote)
    slot = place("10:00", "11:00", @first, session_id: talk.id)

    slot.update!(session_id: "")

    assert_nil talk.reload.slot_id
  end

  test "refuses a session another slot holds" do
    place("10:00", "11:00", @first, session_id: sessions(:keynote).id)

    assert_error :session_id, :taken, build("12:00", "13:00", @first, session_id: sessions(:keynote).id)
  end

  test "leaves its session unscheduled when deleted" do
    slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)

    slot.destroy!

    assert_nil sessions(:keynote).reload.slot_id
  end

  test "stays as an empty slot when its session is deleted" do
    slot = place("10:00", "11:00", @first, session_id: sessions(:keynote).id)

    sessions(:keynote).destroy!

    assert_nil slot.reload.session
  end

  test "is named by its session, then its title, then its day and time" do
    slot = place("10:00", "11:00", @first)

    assert_equal "Day 1 - 10:00 ~ 11:00", slot.name
    slot.update!(title: "午休")
    assert_equal "午休", slot.name
    slot.update!(session_id: sessions(:keynote).id)
    assert_equal "開幕演講", slot.reload.name
  end

  test "keeps a room that a slot occupies, naming the slot" do
    place("10:00", "11:00", @first, title: "午休")

    assert_not @first.destroy
    assert_equal [ "時段仍佔用這個場地：午休，請先移開" ], @first.errors.full_messages
  end

  test "removes its slots with its day" do
    place("10:00", "11:00", @first)

    @day.destroy!

    assert_equal 0, Slot.count
  end

  private

  def build(starts_at, ends_at, *rooms, **attributes)
    Slot.new(day: @day, starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
  end

  def place(...) = build(...).tap(&:save!)

  def assert_error(attribute, type, slot)
    assert_not slot.valid?
    assert slot.errors.added?(attribute, type), slot.errors.full_messages.inspect
  end
end
