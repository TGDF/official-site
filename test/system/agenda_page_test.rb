# frozen_string_literal: true

require "application_system_test_case"

class AgendaPageTest < ApplicationSystemTestCase
  # Uploads from test/fixtures/files, as the Cucumber steps did.
  setup do
    Speaker.create!(name: "John", slug: "john", title: "Sr. Game Engineer", order: 1, description: "Awesome Engineer", avatar: fixture_file_upload("TGDF.png"))
    Speaker.create!(name: "Jane", slug: "jane", title: "Sr. Game Designer", order: 2, description: "Awesome Designer", avatar: fixture_file_upload("TGDF.png"))
    @room = Room.create!(name: "R0", order: 1)
    @day = Day.create!(label: "Day1", date: "2026-07-15")
  end

  test "tells two half-hour sessions apart by their start times" do
    place_talk "John", "Early Talk", "15:00", "15:30"
    place_talk "Jane", "Later Talk", "15:30", "16:00"

    visit "/agenda"

    assert_selector "[data-agenda-filter-target=section]", text: /15:00.*到 15:30.*Early Talk.*John/m
    assert_selector "[data-agenda-filter-target=section]", text: /15:30.*到 16:00.*Later Talk.*Jane/m
  end

  test "links a session to its first speaker" do
    place_talk "John", "Early Talk", "15:00", "15:30"

    visit "/agenda"
    click_on "Early Talk"

    assert_current_path "/speakers/john"
  end

  private

  def place_talk(speaker_name, subject, starts_at, ends_at)
    talk = Session.create!(subject:, description: "Talk description", language: "ZH", speakers: [ Speaker.i18n.find_by!(name: speaker_name) ])
    Slot.create!(day: @day, starts_at:, ends_at:, room_ids: [ @room.id ], session_id: talk.id)
  end
end
