# frozen_string_literal: true

require "javascript_system_test_case"

# What runs now and which room to show are decided in the browser, at the visitor's moment.
class AgendaNowAndFilterWithJavaScriptTest < JavaScriptSystemTestCase
  setup do
    @first, @second = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
  end

  test "marks the slots running now on the event day and jumps to them" do
    now = Time.current.in_time_zone(Agenda::DayComponent::TIME_ZONE)
    day = Day.create!(label: "Today", date: now.to_date)
    Slot.create!(day:, starts_at: [ now - 30.minutes, now.beginning_of_day ].max.strftime("%H:%M"),
                 ends_at: [ now + 30.minutes, now.end_of_day ].min.strftime("%H:%M"), room_ids: [ @first.id ], title: "Running")
    Slot.create!(day: days(:day_one), starts_at: "09:00", ends_at: "10:00", room_ids: [ @first.id ], title: "Another day")

    visit "/agenda"

    assert_selector "article[aria-current=time]", text: "Running"
    assert_no_selector "article[aria-current]", text: "Another day"
    click_on "跳到現在"
    assert_selector "article[aria-current=time]", text: "Running", obscured: false
  end

  test "offers no jump when nothing runs" do
    Slot.create!(day: days(:day_one), starts_at: "09:00", ends_at: "10:00", room_ids: [ @first.id ], title: "Keynote")

    visit "/agenda"

    assert_selector "article", text: "Keynote"
    assert_no_button "跳到現在"
  end

  test "shows one room's slots and the whole venue's, its column taking the width" do
    day = days(:day_one)
    Slot.create!(day:, starts_at: "09:00", ends_at: "10:00", room_ids: [ @first.id, @second.id ], title: "Keynote")
    Slot.create!(day:, starts_at: "10:00", ends_at: "11:00", room_ids: [ @first.id ], title: "First")
    Slot.create!(day:, starts_at: "10:30", ends_at: "11:00", room_ids: [ @second.id ], title: "Second")

    visit "/agenda"
    width = box(find("article", text: "First"))["width"]
    find("ui-segmented-control-item", text: "R2").click

    assert_selector "article", text: "Keynote"
    assert_selector "article", text: "Second"
    assert_no_selector "article", text: "First"
    assert_operator box(find("article", text: "Second"))["width"], :>, width * 1.5
    assert_equal box(find("article", text: "Keynote")).slice("left", "right"), box(find("article", text: "Second")).slice("left", "right")

    find("ui-segmented-control-item", text: "全部").click
    assert_selector "article", text: "First"
  end

  test "slides the filter's fill to the room picked" do
    visit "/agenda"
    from, to = [ "全部", "R2" ].map { box(find("ui-segmented-control-item", text: _1)) }
    fill = find("ui-segmented-control-indicator[data-visible]")
    assert_in_delta from["left"], box(fill)["left"], 1

    find("ui-segmented-control-item", text: "R2").click
    page.evaluate_script("Promise.all(arguments[0].getAnimations().map((animation) => animation.finished)).then(() => true)", fill)

    assert_in_delta to["left"], box(fill)["left"], 1
    assert_in_delta to["width"], box(fill)["width"], 1
  end

  test "hides a start time left without slots on a narrow screen" do
    page.current_window.resize_to(390, 844)
    day = days(:day_one)
    Slot.create!(day:, starts_at: "10:00", ends_at: "11:00", room_ids: [ @first.id ], title: "First")
    Slot.create!(day:, starts_at: "10:30", ends_at: "11:00", room_ids: [ @second.id ], title: "Second")

    visit "/agenda"
    assert_selector "time", text: "10:30"
    find("ui-segmented-control-item", text: "R1").click

    assert_no_selector "time", text: "10:30"
    assert_selector "time", text: "10:00"
  ensure
    page.current_window.resize_to(1400, 1400)
  end

  private

  def box(element) = page.evaluate_script("arguments[0].getBoundingClientRect().toJSON()", element)
end
