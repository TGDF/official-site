# frozen_string_literal: true

require "test_helper"

# The :slots flag decides whether the public schedule reads slots or the old time rows.
class SlotScheduleTest < ActionDispatch::IntegrationTest
  setup do
    @room = Room.create!(name: "R1", order: 1)
    @talk = sessions(:keynote)
    SessionSpeaker.create!(session: @talk, speaker: speakers(:speaker))
  end

  test "lays the agenda out from slots once the flag is on" do
    Flipper.enable(SlotSchedule::FLAG)
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], session_id: @talk.id)

    get agenda_path(lang: :en)

    assert_select "article[style^='grid-row']", text: /開幕演講/
  end

  test "keeps the agenda on time rows while the flag is off" do
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], session_id: @talk.id)

    get agenda_path(lang: :en)

    assert_select "article[style^='grid-row']", count: 0
    assert_select "tbody th", text: agenda_times(:opening).label
  end

  test "times a speaker's session by its slot once the flag is on" do
    Flipper.enable(SlotSchedule::FLAG)
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ @room.id ], session_id: @talk.id)

    get speaker_path(lang: :en, id: speakers(:speaker))

    assert_select "#sessions article", text: /Day 1 - 10:00 - 11:00/
  end

  test "shows TBA for a speaker's session without a slot once the flag is on" do
    Flipper.enable(SlotSchedule::FLAG)

    get speaker_path(lang: :en, id: speakers(:speaker))

    assert_select "#sessions article", text: /TBA/
  end
end
