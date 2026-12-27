# frozen_string_literal: true

require "javascript_system_test_case"

# A visitor's favourites live in their browser, so everything they do with them happens there.
class AgendaFavoritesWithJavaScriptTest < JavaScriptSystemTestCase
  setup do
    rooms = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
    @early, @late, @evening = [ [ "Early", "10:00", "11:00", rooms[0] ], [ "Late", "10:30", "11:30", rooms[1] ], [ "Evening", "17:00", "18:00", rooms[0] ] ].map do |subject, starts_at, ends_at, room|
      Session.create!(subject:, description: "Talk", language: "ZH").tap { |session| Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: [ room.id ], session:) }
    end
  end

  test "keeps the starred sessions by time for the next visit, marking those that overlap" do
    visit "/agenda"
    star "Late", "Early"
    assert_text "時間重疊", count: 0

    visit "/agenda"
    open_favorites

    assert_equal %w[Early Late], all("li h4").map(&:text)
    assert_selector "li", text: "時間重疊", count: 2
  end

  test "says how to add one while there is none" do
    visit "/agenda"
    open_favorites

    assert_text "還沒有收藏"
    assert_button "帶到其他裝置", disabled: true
    assert_button "議程表只看收藏", disabled: true
  end

  test "keeps one taken off in the list until it is opened again" do
    visit "/agenda"
    star "Early", "Evening"
    open_favorites

    unstar "Early"
    assert_selector "li[data-removed]", text: "Early"
    assert_selector "article:not([data-favorite])", text: "Early"

    page.send_keys :escape
    assert_no_selector "ui-dialog-content"
    open_favorites
    assert_no_selector "li", text: "Early"
    assert_selector "li", text: "Evening"
  end

  test "leaves only the favourites in the agenda, and everything again" do
    visit "/agenda"
    star "Evening"
    open_favorites
    click_on "議程表只看收藏"

    assert_selector "article:not([data-unmatched])", count: 1, text: "Evening"
    assert_selector "button[data-active]", text: "1"

    click_on "顯示全部議程"
    assert_no_selector "article[data-unmatched]"
  end

  test "shows everything again once the last favourite is gone" do
    visit "/agenda"
    star "Evening"
    open_favorites
    click_on "議程表只看收藏"
    assert_selector "article[data-unmatched]", text: "Early"

    unstar "Evening"

    assert_no_selector "article[data-unmatched]"
  end

  test "leads from the list to the session, even where the picks hid it" do
    page.current_window.resize_to(390, 844)
    visit "/agenda"
    star "Evening"
    click_on "篩選"
    settle
    within("ui-dialog-content") { click_on "R2" }
    assert_no_selector "article", text: "Evening", visible: :visible
    page.send_keys :escape
    assert_no_selector "ui-dialog-content"

    open_favorites
    click_on "Evening"

    assert_no_selector "ui-dialog-content"
    assert_selector "article", text: "Evening", obscured: false
  ensure
    page.current_window.resize_to(1400, 1400)
  end

  test "carries the favourites to another device, which adds them to its own after asking" do
    visit "/agenda"
    star "Early", "Evening"
    open_favorites
    click_on "帶到其他裝置"
    address = find("p", text: "#favorites=").text
    assert_selector "svg[aria-label='收藏連結的 QR Code'] path[d^=M]"
    assert_equal "/agenda?openExternalBrowser=1#favorites=#{@early.id},#{@evening.id}", address[%r{/agenda.*}]

    page.execute_script("localStorage.clear()")
    visit "/agenda"
    star "Early"
    visit "about:blank"
    visit address

    assert_text "連結裡有 1 場還沒收藏的議程"
    settle
    click_on "加入收藏"
    assert_equal %w[Early Evening], all("li h4").map(&:text)
    assert_equal "/agenda", page.current_url[%r{/agenda.*}]
  end

  test "follows what another page of the browser keeps, instead of writing over it" do
    visit "/agenda"
    star "Early"
    first = page.current_window
    second = page.open_new_window
    page.within_window(second) do
      visit "/agenda"
      star "Evening"
    end

    page.switch_to_window(first)
    assert_selector "article[data-favorite]", text: "Evening"
    star "Late"
    visit "/agenda"
    assert_selector "article[data-favorite]", count: 3
  ensure
    second&.close
  end

  test "adds nothing from a link the visitor turns down, or that names no session of the year" do
    visit "/agenda#favorites=#{@late.id}"
    assert_text "連結裡有 1 場還沒收藏的議程"
    settle
    click_on "不用"
    assert_no_selector "ui-dialog-content"
    assert_no_selector "article[data-favorite]"

    visit "about:blank"
    visit "/agenda#favorites=0"
    assert_selector "ui-dialog-content", text: "還沒有收藏"
  end

  private

  def star(*subjects)
    subjects.each do |subject|
      find("article [aria-label='收藏：#{subject}']").click
      assert_selector "article[data-favorite]", text: subject
    end
  end

  def unstar(subject)
    find("li [aria-label='收藏：#{subject}']").click
  end

  def open_favorites
    find("[data-agenda-panel-page-param=favorites]", match: :first).click
    settle
  end

  # Once the panel has kept its place for some frames.
  def settle
    page.evaluate_async_script(<<~JS, find("ui-dialog-content"))
      const [part, done] = arguments
      let last, still = 0
      const watch = () => {
        const now = JSON.stringify([part.getBoundingClientRect(), getComputedStyle(part).opacity])
        still = now === last ? still + 1 : 0
        last = now
        still > 10 ? done() : requestAnimationFrame(watch)
      }
      watch()
    JS
  end
end
