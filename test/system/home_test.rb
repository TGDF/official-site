# frozen_string_literal: true

require "application_system_test_case"

class HomeTest < ApplicationSystemTestCase
  # Uploads from test/fixtures/files, as the Cucumber steps did.
  test "displays the latest news" do
    News.create!(title: "Demo", content: "A news", slug: "demo", status: "published", author: admin_users(:admin), thumbnail: fixture_file_upload("TGDF.png"))

    visit "/"

    assert_text "Demo"
  end

  test "names itself over the year's hatching until it has a slide" do
    visit "/"

    assert_css "h1", count: 1, text: "Main Site"
    assert_no_css "#slider"
  end

  test "shows a slide" do
    Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home")

    visit "/"

    assert_css "#slider ui-carousel-item", count: 1
  end

  test "shows the slides and the dates over the call for proposals" do
    Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "home")
    sites(:main).update!(cfp_only_mode: true)

    visit "/"

    assert_css "#slider ui-carousel-item", count: 1
    assert_css "section[aria-label=活動資訊]", text: "日期未定"
    assert_css "#proposal"
    assert_no_css "#ticket"
  end
end
