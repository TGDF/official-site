# frozen_string_literal: true

require "javascript_system_test_case"

# A record's title link covers its whole card, which only a browser lays out.
class RecordLinksWithJavaScriptTest < JavaScriptSystemTestCase
  setup do
    @guest = Speaker.create!(name: "林小明", title: "製作人", slug: "guest", description: "介紹", avatar: fixture_file_upload("Aotoki.jpg"))
  end

  test "opens a speaker from their picture" do
    visit "/speakers"
    within("article", text: "林小明") { press find("img") }

    assert_current_path "/speakers/guest"
  end

  test "opens a session's first speaker from anywhere on its card, and another speaker from their name" do
    talk = sessions(:keynote)
    [ speakers(:speaker), @guest ].each { SessionSpeaker.create!(session: talk, speaker: it) }
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ Room.create!(name: "R1", order: 1).id ], session: talk)

    visit "/agenda"
    within("article", text: "開幕演講") { press find("[data-testid=slot-rooms]") }
    assert_current_path "/speakers/sample-speaker"

    visit "/agenda"
    click_link "林小明"
    assert_current_path "/speakers/guest"
  end

  private

  # Presses where the part is drawn, as a pointer does; `click` refuses a part the link covers.
  def press(part)
    scroll_to(part, align: :center)
    page.driver.browser.action.move_to(part.native).click.perform
  end
end
