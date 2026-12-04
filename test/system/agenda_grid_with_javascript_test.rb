# frozen_string_literal: true

require "javascript_system_test_case"

# The slot agenda lays out by CSS Grid, so only a browser shows the boxes it draws.
class AgendaGridWithJavaScriptTest < JavaScriptSystemTestCase
  setup do
    # The app server runs in another thread, which reads flags from the database rather than this
    # thread's memory adapter; the test's transaction keeps the flag from outliving it.
    Flipper.instance = Flipper.configuration.default
    Flipper.enable(SlotSchedule::FLAG)
    sessions(:keynote).update_columns(time_id: nil)
    day = days(:day_one)
    first, second = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
    Slot.create!(day:, starts_at: "09:00", ends_at: "10:00", room_ids: [ first.id, second.id ], title: "Keynote")
    Slot.create!(day:, starts_at: "10:00", ends_at: "10:30", room_ids: [ first.id ], title: "Short")
    Slot.create!(day:, starts_at: "10:00", ends_at: "11:00", room_ids: [ second.id ], title: "Long")
  end

  test "spans a slot over its rooms and lines slots up by their times" do
    visit "/agenda"

    keynote, short, long = %w[Keynote Short Long].map { |title| box(find("article", text: title)) }
    assert_in_delta short["width"] + long["width"], keynote["width"], 8
    assert_in_delta short["top"], long["top"], 1
    assert_operator long["height"], :>, short["height"]
  end

  test "lists slots one under another on a narrow screen" do
    page.current_window.resize_to(390, 844)
    visit "/agenda"

    short, long = %w[Short Long].map { |title| box(find("article", text: title)) }
    assert_operator long["top"], :>=, short["top"] + short["height"]
    assert_selector "article", text: "R1, R2"
  ensure
    page.current_window.resize_to(1400, 1400)
  end

  private

  def box(element) = page.evaluate_script("arguments[0].getBoundingClientRect().toJSON()", element)
end
