# frozen_string_literal: true

require "javascript_system_test_case"

class HomeWithJavaScriptTest < JavaScriptSystemTestCase
  test "turns the slides into a carousel" do
    2.times { Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home") }

    visit "/"

    # Swiper shows one slide at a time, so the others need not count as visible.
    assert_css "#slider.swiper-initialized .swiper-slide", minimum: 2, visible: :all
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
end
