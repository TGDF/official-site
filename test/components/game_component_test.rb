# frozen_string_literal: true

require "test_helper"

class GameComponentTest < ViewComponent::TestCase
  test "shows the game name" do
    render_game

    assert_selector "h3", text: "遠古神話"
  end

  test "shows the game description" do
    render_game

    assert_selector "[data-testid=game-description]", text: "範例遊戲"
  end

  test "fills the card's width with the thumbnail" do
    render_game

    assert_selector "img.w-full[width='640'][height='360']"
  end

  test "stretches its name's link over the picture, and links the team and video, when the game has them" do
    render_game(website: "https://basaltic.tw", video: "https://video.example")

    assert_selector "article > .relative:not(:has([data-testid=game-team])) h3 a[data-stretched][href='https://basaltic.tw']", text: "遠古神話"
    assert_link "玄武工作室", href: "https://basaltic.tw"
    assert_link "觀看影片", href: "https://video.example"
  end

  test "shows the team unlinked without a website and leaves out a missing video" do
    render_game

    assert_no_link
    assert_text "玄武工作室"
    assert_no_text "觀看影片"
  end

  private

  def render_game(**links)
    game = IndieSpace::Game.create!(name: "遠古神話", description: "範例遊戲", team: "玄武工作室",
                                    thumbnail: fixture_file_upload("TGDF.png"), **links)
    with_request_url("/") { render_inline(GameComponent.new(game:)) }
  end
end
