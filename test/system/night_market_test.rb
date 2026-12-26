# frozen_string_literal: true

require "application_system_test_case"

class NightMarketTest < ApplicationSystemTestCase
  # Uploads from test/fixtures/files, as the Cucumber steps did.
  setup do
    sites(:main).update!(night_market_enabled: true)
    NightMarket::Game.create!(name: "遠古神話", description: "範例遊戲", team: "玄武工作室", website: "https://basaltic.tw", video: "https://www.youtube.com/watch?v=QBYZAZlH9cw", thumbnail: fixture_file_upload("TGDF.png"))
    NightMarket::Game.create!(name: "九日", description: "範例遊戲", team: "赤燭", website: "", video: "", thumbnail: fixture_file_upload("TGDF.png"))
  end

  test "lists the games" do
    visit_night_market

    assert_css "h2[data-testid=game-name]", text: "遠古神話"
    assert_css "h2[data-testid=game-name]", text: "九日"
  end

  test "shows each team with a link to its website when it has one" do
    visit_night_market

    assert_css "[data-testid=game-team] a[href='https://basaltic.tw']", text: "玄武工作室"
    assert_css "[data-testid=game-team]", text: "赤燭"
  end

  test "shows a video button" do
    visit_night_market

    assert_css "[data-testid=game-video] a[href='https://www.youtube.com/watch?v=QBYZAZlH9cw']"
  end

  test "shows its own slide in the hero" do
    slide = Slider.create!(image: fixture_file_upload("TGDF.png"), language: "zh-TW", page: "night_market")

    visit_night_market

    assert_css "main img[src*='#{slide.image.variant(:legacy_large).variation.key}']"
  end

  test "shows a text block" do
    Block.create!(content: "Hello World", language: "zh-TW", component_type: "text", page: "night_market")

    visit_night_market

    assert_css "[data-testid=text-block]", text: "Hello World"
  end

  test "shows a twitch embed" do
    Block.create!(content: "tgdf_official", language: "zh-TW", component_type: "twitch_live", page: "night_market")

    visit_night_market

    assert_css "iframe[title='Twitch tgdf_official']"
  end

  test "translates the menu item to English" do
    visit "/en"
    Block.create!(content: "Hello World", language: "en", component_type: "text", page: "night_market")
    within_main_menu { click_on "Nightmarket Festival" }

    assert_css "[data-testid=text-block]", text: "Hello World"
  end

  private

  def visit_night_market
    visit "/"
    within_main_menu { click_on "遊戲夜市" }
  end
end
