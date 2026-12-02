# frozen_string_literal: true

require "application_system_test_case"

module Admin
  module IndieSpace
    class AdminGamesTest < ApplicationSystemTestCase
      setup { sign_in create(:admin_user) }

      test "lists every game" do
        games = create_list(:game, 5, type: "IndieSpace::Game")

        visit admin_indie_space_games_path

        games.each { |game| assert_text game.name }
      end

      test "edits a game" do
        game = create(:game, type: "IndieSpace::Game")

        visit edit_admin_indie_space_game_path(game)
        fill_in "indie_space_game_name", with: "New Game Name"
        attach_file "indie_space_game_thumbnail", file_fixture("TGDF.png")
        click_on "更新獨立遊戲"

        assert_text "New Game Name"
      end

      test "deletes a game" do
        game = create(:game, type: "IndieSpace::Game")

        visit admin_indie_space_games_path
        within first("td", text: game.name).first(:xpath, ".//..") do
          click_on "刪除"
        end

        assert_no_text game.name
      end
    end
  end
end
