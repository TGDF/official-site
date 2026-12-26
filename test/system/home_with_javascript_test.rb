# frozen_string_literal: true

require "javascript_system_test_case"

class HomeWithJavaScriptTest < JavaScriptSystemTestCase
  test "turns the slides into a carousel that plays" do
    2.times { Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home") }

    visit "/"

    # The carousel shows one slide at a time, so the others need not count as visible.
    assert_css "ui-carousel#slider[data-playing] ui-carousel-item[aria-roledescription=slide]", count: 2, visible: :all
  end

  test "opens the menu on a narrow screen and reports it expanded" do
    page.current_window.resize_to(390, 844)
    visit "/"

    find("button[aria-label='選單']").click

    assert_selector "button[aria-label='選單'][aria-expanded=true]"
    assert_selector "#main-menu-items", visible: :visible
  ensure
    page.current_window.resize_to(1400, 1400)
  end

  test "keeps the menu behind the toggle on a large screen" do
    page.current_window.resize_to(1024, 900)
    visit "/"

    assert_selector "button[aria-label='選單'][aria-expanded=false]"
    assert_selector "#main-menu-items", visible: :hidden
  ensure
    page.current_window.resize_to(1400, 1400)
  end

  test "shows the menu as one row beside the logo on an extra large screen" do
    page.current_window.resize_to(1400, 900)
    visit "/"

    assert_no_selector "button[aria-label='選單']"
    within("#main-menu-items") do
      assert_link "首頁"
      assert_link "English"
    end
    home, english = [ "首頁", "English" ].map { |name| find_by_id("main-menu-items").find_link(name).rect }

    assert_equal home.y, english.y
  end

  test "folds the menu back behind the toggle below extra large" do
    page.current_window.resize_to(1400, 900)
    visit "/"
    assert_link "首頁"

    page.current_window.resize_to(1024, 900)

    assert_selector "button[aria-label='選單'][aria-expanded=false]"
    assert_selector "#main-menu-items", visible: :hidden
  ensure
    page.current_window.resize_to(1400, 1400)
  end
end
