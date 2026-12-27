# frozen_string_literal: true

require "javascript_system_test_case"

# What runs now and which sessions to show are decided in the browser, at the visitor's moment.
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

  test "shows the picked rooms' slots and the whole venue's, their columns taking the width" do
    slot "09:00", "10:00", [ @first, @second ], title: "Keynote"
    slot "10:00", "11:00", [ @first ], title: "First"
    slot "10:30", "11:00", [ @second ], title: "Second"

    visit "/agenda"
    width = box(find("article", text: "First"))["width"]
    pick "R2"

    assert_selector "article", text: "Keynote"
    assert_selector "article", text: "Second"
    assert_no_selector "article", text: "First"
    assert_operator box(find("article", text: "Second"))["width"], :>, width * 1.5
    assert_equal box(find("article", text: "Keynote")).slice("left", "right"), box(find("article", text: "Second")).slice("left", "right")

    click_on "全部清除"
    assert_selector "article", text: "First"
    assert_button "全部清除", disabled: true
  end

  test "sets a session of another language back on a wide screen, and a break stays as it is" do
    talks
    visit "/agenda"
    pick "英文"

    assert_selector "article:not([data-unmatched])", text: "English"
    assert_equal "0.5", opacity_of("Chinese")
    assert_equal "1", opacity_of("Lunch")
    assert_button "篩選 1"
    assert_button "看 1 場議程"
  end

  test "leaves only what fits on a narrow screen, breaks aside too" do
    on_phone do
      talks
      visit "/agenda"
      pick "英文"
      click_on "看 1 場議程"

      assert_selector "article", text: "English", obscured: false
      assert_no_selector "article", text: "Chinese"
      assert_no_selector "article", text: "Lunch"
      assert_no_selector "time", text: "12:00"
      assert_no_button "看 1 場議程"
    end
  end

  test "widens within a kind and narrows across kinds" do
    talks
    visit "/agenda"
    pick "英文", "中文"
    assert_button "看 2 場議程"

    toggle "R2"
    assert_button "看 1 場議程"
    assert_button "篩選 3"
  end

  test "says so on a day without a session that fits, and offers no way to it" do
    talks
    visit "/agenda"
    pick "R2", "英文"

    assert_text "這天沒有符合的場次"
    assert_button "看 0 場議程", disabled: true
  end

  test "keeps the picks for the next visit" do
    talks
    visit "/agenda"
    pick "英文"
    assert_button "篩選 1"

    visit "/agenda"

    assert_button "篩選 1"
    assert_selector "article[data-unmatched]", text: "Chinese"
  end

  test "opens the filter again on a page returned to, though it was left open" do
    talks
    Session.where.not(slot_id: nil).find_each { |session| SessionSpeaker.create!(session:, speaker: speakers(:speaker)) }
    visit "/agenda"
    pick "英文"
    within("article", text: "English") { click_on "English" }
    assert_current_path "/speakers/#{speakers(:speaker).slug}"

    page.go_back
    assert_button "篩選 1"
    assert_no_selector "ui-dialog-content"
    click_on "篩選 1"
    click_on "全部清除"

    assert_no_selector "article[data-unmatched]"
  end

  test "leaves the page in use beside the filter on a wide screen, and covers it on a narrow one" do
    talks
    visit "/agenda"
    click_on "篩選"
    assert_selector "ui-dialog-content", text: "篩選議程"
    assert_not page.evaluate_script("document.querySelector('article').closest('[inert]') !== null")

    on_phone do
      visit "/agenda"
      click_on "篩選"
      assert_selector "ui-dialog-content[data-presentation=sheet]", text: "篩選議程"
      page.send_keys :escape
      assert_no_selector "ui-dialog-content"
    end
  end

  private

  def slot(starts_at, ends_at, rooms, **attributes)
    Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: rooms.map(&:id), **attributes)
  end

  def talks
    slot "10:00", "11:00", [ @first ], session: Session.create!(subject: "English", description: "Talk", language: "EN")
    slot "10:00", "11:00", [ @second ], session: Session.create!(subject: "Chinese", description: "Talk", language: "ZH")
    slot "12:00", "13:00", [ @first ], title: "Lunch"
  end

  def pick(*names)
    click_on "篩選"
    settle find("ui-dialog-content")
    names.each { |name| toggle name }
  end

  def toggle(name)
    within("ui-dialog-content") { click_on name }
    assert_selector "ui-toggle button[aria-pressed=true]", text: name
  end

  def on_phone
    page.current_window.resize_to(390, 844)
    yield
  ensure
    page.current_window.resize_to(1400, 1400)
  end

  def opacity_of(heading)
    slot = find("article", text: heading)
    settle slot
    page.evaluate_script("getComputedStyle(arguments[0]).opacity", slot)
  end

  # Once the part has kept its place and its opacity for some frames, so a move about to start counts too.
  def settle(part)
    page.evaluate_async_script(<<~JS, part)
      const [part, done] = arguments
      const look = () => JSON.stringify([part.getBoundingClientRect(), getComputedStyle(part).opacity])
      let last, still = 0
      const watch = () => {
        still = look() === last ? still + 1 : 0
        last = look()
        still > 10 ? done() : requestAnimationFrame(watch)
      }
      watch()
    JS
  end

  def box(element) = page.evaluate_script("arguments[0].getBoundingClientRect().toJSON()", element)
end
