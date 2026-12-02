# frozen_string_literal: true

require "application_system_test_case"

class AgendaPageTest < ApplicationSystemTestCase
  # Uploads from test/fixtures/files, as the Cucumber steps did.
  setup do
    Speaker.create!(name: "John", slug: "john", title: "Sr. Game Engineer", order: 1, description: "Awesome Engineer", avatar: fixture_file_upload("TGDF.png"))
    Speaker.create!(name: "Jane", slug: "jane", title: "Sr. Game Designer", order: 2, description: "Awesome Designer", avatar: fixture_file_upload("TGDF.png"))
    Room.create!(name: "R0", order: 1)
    day = AgendaDay.create!(label: "Day1", date: "2026-07-15")
    AgendaTime.create!(label: "Day1 - 15:00-16:00", day:, order: 1, single: true)
  end

  test "tells two half-hour sessions apart within one slot" do
    create_talk "John", "Early Talk", time: "Day1 - 15:00-16:00", begin_at: "2026-07-15 15:00", end_at: "15:30"
    create_talk "Jane", "Later Talk", time: "Day1 - 15:00-16:00", begin_at: "2026-07-15 15:30", end_at: "16:00"

    visit "/agenda"

    assert_text "Day1 - 15:00-16:00"
    assert_text "Early Talk"
    assert_text "15:00 - 15:30"
    assert_text "Later Talk"
    assert_text "15:30 - 16:00"
  end

  private

  def create_talk(speaker_name, subject, time:, begin_at:, end_at:)
    Agenda.create!(
      subject:,
      description: "Talk description",
      language: "ZH",
      time: AgendaTime.find_by!(label: time),
      begin_at:,
      end_at:,
      speakers: [ Speaker.i18n.find_by!(name: speaker_name) ]
    )
  end
end
