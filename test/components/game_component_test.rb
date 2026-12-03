# frozen_string_literal: true

require "test_helper"

class GameComponentTest < ViewComponent::TestCase
  setup do
    game = IndieSpace::Game.create!(name: "遠古神話", description: "範例遊戲", team: "玄武工作室",
                             thumbnail: fixture_file_upload("TGDF.png"))
    with_request_url("/") { render_inline(GameComponent.new(game:)) }
  end

  test "shows the game name" do
    assert_selector ".indie-game__name", text: "遠古神話"
  end

  test "shows the game description" do
    assert_selector ".indie-game__description", text: "範例遊戲"
  end

  test "shows the game team" do
    assert_selector ".indie-game__team", text: "玄武工作室"
  end
end
