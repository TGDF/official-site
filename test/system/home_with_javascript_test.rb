# frozen_string_literal: true

require "javascript_system_test_case"

class HomeWithJavaScriptTest < JavaScriptSystemTestCase
  test "turns the slides into a carousel" do
    2.times { Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home") }

    visit "/"

    assert_css "#slider.swiper-initialized .swiper-slide", minimum: 2
  end
end
