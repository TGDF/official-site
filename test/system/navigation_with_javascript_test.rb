# frozen_string_literal: true

require "javascript_system_test_case"

# The site header, whose places only a browser lays out: from 1280px a row of tools over the logo and the page
# links, below it a menu over the whole screen before the key visual.
class NavigationWithJavaScriptTest < JavaScriptSystemTestCase
  setup do
    sites(:main).update!(night_market_status: "open", streaming_enabled: true, streaming_track_1_url: "https://live.example",
                         streaming_track_3_url: "https://register.example", survey_url: "https://survey.example", survey_enabled_at: 1.day.ago)
    page.current_window.resize_to(1280, 900)
  end

  teardown { page.current_window.resize_to(1400, 1400) }

  test "keeps each row on one line inside the page's margins with every section and call to action" do
    { "/" => %w[獨立遊戲空間 會後問卷], "/en" => [ "Indie Space", "Survey" ] }.each do |path, names|
      visit path

      within("#main-menu") { names.each { assert_link it } }
      assert_empty broken_entries, path
      assert_equal 2, rows
    end
  end

  test "starts the page links at one place whatever the width of the year's logo" do
    starts = [ 90, 200 ].map do |width|
      logo = Vips::Image.black(width, 64).copy(interpretation: :srgb).write_to_buffer(".png")
      sites(:main).logo.attach(io: StringIO.new(logo), filename: "logo.png")
      visit "/"
      assert_equal width, find("#main-menu img").rect.width
      find_by_id("main-menu-items").rect.x
    end

    assert_equal 1, starts.uniq.size, starts.inspect
  end

  test "lets the tools scroll away and the page links stay, until the keyboard reaches the tools" do
    visit "/"
    scroll_to 0, 600
    assert_equal [ false, true ], [ "會後問卷", "新聞" ].map { in_view?(it) }

    find("body").send_keys(:tab)
    assert_selector "[data-testid=header-tools] button:focus-visible"
    assert_equal [ true, true ], [ "會後問卷", "新聞" ].map { in_view?(it) }
  end

  test "opens the menu over a short screen with its words clear of the slanted band" do
    page.current_window.resize_to(390, 420)
    visit "/en"
    find("button[aria-controls=main-menu-items]").click

    assert_selector "#main-menu-items[data-open]:not([data-starting-style])"
    assert_equal evaluate_script("document.documentElement.clientWidth"), find_by_id("main-menu-items").rect.width
    assert_empty words_on_the_band

    find("button[aria-controls=main-menu-items]").click
    assert_no_selector "#main-menu-items"
  end

  test "stacks the calls to action under the language and the colours on a phone" do
    page.current_window.resize_to(500, 900)
    visit "/"
    find("button[aria-label='選單']").click

    within("#main-menu-items") do
      settings = [ find_link("English"), find_button("外觀：自動") ].map(&:rect)
      calls = %w[前往參與 事前登錄 會後問卷].map { find_link(it).rect }

      assert_operator settings.map { it.y + it.height }.max, :<=, calls.first.y
      assert_equal 1, calls.map(&:x).uniq.size
      assert_equal calls.map(&:y).sort.uniq, calls.map(&:y)
    end
  end

  private

  # The menu's bare words that reach the band, which rises at 45 degrees from the menu's bottom left corner.
  def words_on_the_band = evaluate_script(<<~JS)
    ((bottom) => [...document.querySelectorAll("#main-menu-items li:has(> a[class*=ribbon], > [role=separator]) a, #main-menu-items ul:last-of-type li:first-child a")].filter((entry) => {
      const label = document.createRange()
      label.selectNodeContents(document.createTreeWalker(entry, NodeFilter.SHOW_TEXT, (node) => node.data.trim() ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_SKIP).nextNode())
      const { right, bottom: foot } = label.getBoundingClientRect()
      return right > bottom - foot
    }).map((entry) => entry.textContent.trim()))(document.querySelector("#main-menu-items > div").getBoundingClientRect().bottom)
  JS

  def in_view?(name) = find_by_id("main-menu").find_link(name).rect.then { it.y >= evaluate_script("scrollY") }

  def rows = evaluate_script(<<~JS)
    new Set([...document.querySelectorAll("#main-menu a")].filter((link) => link.offsetWidth && !link.querySelector("img"))
      .map((link) => link.getBoundingClientRect()).map(({ top, bottom }) => Math.round((top + bottom) / 2))).size
  JS

  # The entries that break over lines or run into the margin the logo keeps on its side.
  def broken_entries = evaluate_script(<<~JS)
    ((margin) => [...document.querySelectorAll("#main-menu a")].filter((entry) => entry.offsetWidth && entry.textContent.trim()).filter((entry) => {
      const label = document.createRange()
      const text = document.createTreeWalker(entry, NodeFilter.SHOW_TEXT, (node) => node.data.trim() ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_SKIP)
      label.selectNodeContents(text.nextNode())
      return label.getClientRects().length > 1 || entry.getBoundingClientRect().right > document.documentElement.clientWidth - margin + 1
    }).map((entry) => entry.textContent.trim()))(document.querySelector("#main-menu img").getBoundingClientRect().left)
  JS
end
