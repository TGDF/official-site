# frozen_string_literal: true

require "javascript_system_test_case"

# What moves from one front page to the next; only a browser runs a view transition.
class PageTransitionWithJavaScriptTest < JavaScriptSystemTestCase
  # Notes, as each page is drawn, which parts enter and what the two pages share.
  RECORD = <<~JS
    window.drawn = []
    const marked = (name) => [...document.querySelectorAll(`[data-${name}]`)]
    const note = (when) => window.drawn.push({
      when,
      head: marked("shared").some((target) => target.dataset.pageTransitionTarget === "hold"),
      shared: marked("shared").filter((target) => target.dataset.pageTransitionTarget !== "hold").map((target) => `${target.dataset.pageTransitionTarget} of ${target.closest("article, section").querySelector("h1, h2, h3").textContent.trim()}`),
      delays: marked("entering").map((part) => parseFloat(getComputedStyle(part).animationDelay) * 1000)
    })
    const start = document.startViewTransition.bind(document)
    document.startViewTransition = (render) => { note("leaving"); return start(render) }
    addEventListener("turbo:render", () => note("arriving"))
  JS

  setup do
    page.current_window.resize_to(1400, 900)
    @guest = Speaker.create!(name: "林小明", title: "製作人", slug: "guest", description: "介紹", avatar: fixture_file_upload("Aotoki.jpg"))
  end

  teardown { page.current_window.resize_to(1400, 1400) }

  test "carries the pressed speaker's picture and name to their page, and back to the list" do
    open_and_record "/speakers"
    click_link "林小明"
    assert_settled "/speakers/guest"

    assert_equal [ [ "picture of 林小明", "name of 林小明" ] ] * 2, drawn.pluck("shared")

    page.go_back
    assert_settled "/speakers"

    returned = drawn
    assert_equal [ [ "picture of 林小明", "name of 林小明" ] ] * 2, returned.pluck("shared")
    assert_operator returned.last["delays"].max, :<=, 0
  end

  test "carries the picture beside the pressed link, when a speaker is on the page several times" do
    Room.create!(name: "R1", order: 1)
    [ sessions(:keynote), Session.create!(subject: "閉幕演講", description: "介紹") ].zip([ "09:00", "10:00" ], [ "09:30", "10:30" ]) do |session, starts_at, ends_at|
      SessionSpeaker.create!(session:, speaker: @guest)
      Slot.create!(day: days(:day_one), starts_at:, ends_at:, session:, room_ids: Room.ids)
    end
    open_and_record "/agenda"
    within("article", text: "閉幕演講") { click_link "林小明" }
    assert_settled "/speakers/guest"

    assert_equal [ "picture of 閉幕演講" ], drawn.first["shared"]
  end

  test "keeps the head of a page in place only while the reader sees it" do
    12.times { |order| Speaker.create!(name: "講者 #{order}", title: "製作人", slug: "more-#{order}", description: "介紹", avatar: fixture_file_upload("Aotoki.jpg")) }
    open_and_record "/speakers"
    page.execute_script("scrollTo({ top: document.body.scrollHeight, behavior: 'instant' })")
    find_link("講者 11").send_keys :enter
    assert_settled "/speakers/more-11"

    assert_equal [ false, true ], drawn.pluck("head")

    page.go_back
    assert_settled "/speakers"
    assert_equal [ true, false ], drawn.pluck("head")
  end

  test "lets the parts of a page enter one after another, from its top left corner on" do
    open_and_record "/speakers/guest"
    within("header") { click_link "講者" }
    assert_settled "/speakers"

    delays = drawn.last["delays"]
    assert_operator delays.size, :>, 0
    assert_operator delays.max, :<=, 200
  end

  test "enters once when Turbo shows its cached page before the new one" do
    open_and_record "/speakers"
    click_link "林小明"
    assert_settled "/speakers/guest"
    drawn
    within("header") { click_link "講者" }
    assert_settled "/speakers"

    visit = drawn
    assert_equal %w[leaving arriving arriving], visit.pluck("when")
    cached, fresh = visit.last(2)
    assert_operator cached["delays"].max, :>, fresh["delays"].max
    assert_operator fresh["delays"].max, :<=, -100
  end

  test "changes the page at once for a reader who asks for less motion" do
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [ { name: "prefers-reduced-motion", value: "reduce" } ])
    open_and_record "/speakers"
    click_link "林小明"
    assert_settled "/speakers/guest"

    assert_equal [ [ "arriving", [] ] ], drawn.pluck("when", "delays")
  ensure
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [])
  end

  private

  def open_and_record(path)
    visit path
    assert_selector "html[data-controller~=page-transition]"
    page.execute_script(RECORD)
  end

  # The page is open and every part of it has come to rest.
  def assert_settled(path)
    assert_current_path path
    assert_no_selector "html[data-turbo-visit-direction]", visible: :all
    assert_no_selector "[data-entering]", visible: :all
  end

  # What the visits since the last reading drew.
  def drawn = page.evaluate_script("window.drawn.splice(0)")
end
