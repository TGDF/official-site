# frozen_string_literal: true

require "application_system_test_case"

class SpeakersTest < ApplicationSystemTestCase
  # Uploads from test/fixtures/files, as the Cucumber steps did.
  setup do
    @john = Speaker.create!(name: "John", slug: "john", title: "Sr. Game Engineer", order: 1, description: "Awesome Engineer", avatar: fixture_file_upload("TGDF.png"))
    Speaker.create!(name: "Jane", slug: "jane", title: "Sr. Game Designer", order: 2, description: "Awesome Designer", avatar: fixture_file_upload("TGDF.png"))
  end

  test "lists the speakers" do
    visit_speakers

    assert_text "John"
    assert_text "Jane"
  end

  test "shows a speaker detail" do
    visit_john

    assert_text "John"
    assert_text "Sr. Game Engineer"
    assert_text "Awesome Engineer"
  end

  test "shows the speaker avatar at its large size" do
    visit_john

    assert_selector "#speaker img[width='370'][height='370']"
  end

  test "hides the translation info of a talk that is not translated" do
    Agenda.create!(
      subject: "Solo Chinese Talk",
      description: "Talk description",
      language: "ZH",
      translated_language: "ZH",
      translated_type: "sentence",
      speakers: [ @john ]
    )

    visit_john

    assert_text "Solo Chinese Talk"
    assert_no_text "逐句翻譯為中文"
  end

  test "shows the session time of a talk" do
    day = AgendaDay.create!(label: "Day1", date: "2024-07-10")
    time = AgendaTime.create!(label: "08:00-09:00", day:, order: 1)
    Agenda.create!(
      subject: "Timed Talk",
      description: "Talk description",
      language: "ZH",
      time:,
      begin_at: "10:00",
      end_at: "10:30",
      speakers: [ @john ]
    )

    visit_john

    assert_text "Day1 - 10:00 - 10:30"
  end

  private

  def visit_speakers
    visit "/"
    within_main_menu { click_on "講者" }
  end

  def visit_john
    visit_speakers
    click_on "John"
  end
end
