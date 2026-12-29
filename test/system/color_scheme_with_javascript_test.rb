# frozen_string_literal: true

require "javascript_system_test_case"

# The front's colours, which follow the system until the reader picks light or dark.
class ColorSchemeWithJavaScriptTest < JavaScriptSystemTestCase
  LIGHT = "rgba(255, 255, 255, 1)"
  DARK = "rgba(20, 20, 20, 1)"

  setup do
    page.current_window.resize_to(1280, 900)
    system_prefers "light"
  end

  teardown do
    page.current_window.resize_to(1400, 1400)
    system_prefers ""
  end

  test "follows the system as it changes" do
    visit "/news"
    assert_ground LIGHT

    system_prefers "dark"
    assert_ground DARK
  end

  test "keeps the scheme picked over the system's, on the next page and after a reload" do
    visit "/news"
    turn from: "自動", to: "淺色"
    turn from: "淺色", to: "深色"
    assert_ground DARK

    within("#main-menu") { click_on "講者" }
    assert_current_path "/speakers"
    assert_button "外觀：深色"
    assert_ground DARK

    refresh
    assert_button "外觀：深色"
    assert_ground DARK
  end

  test "goes back to the system's from dark" do
    visit "/news"
    turn from: "自動", to: "淺色"
    turn from: "淺色", to: "深色"
    turn from: "深色", to: "自動"
    assert_ground LIGHT

    system_prefers "dark"
    refresh
    assert_ground DARK
  end

  test "turns to dark from the menu on a phone" do
    page.current_window.resize_to(500, 900)
    visit "/news"
    find("button[aria-label='選單']").click

    within("#main-menu-items") do
      turn from: "自動", to: "淺色"
      turn from: "淺色", to: "深色"
    end
    assert_ground DARK
  end

  test "keeps the admin light" do
    system_prefers "dark"
    visit "/admin/sign_in"

    assert_ground "rgba(240, 240, 240, 1)"
  end

  private

  def turn(from:, to:)
    click_on "外觀：#{from}"
    assert_button "外觀：#{to}"
  end

  def system_prefers(scheme)
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: scheme } ])
  end

  def assert_ground(color) = assert_equal(color, find("body").style("background-color")["background-color"])
end
