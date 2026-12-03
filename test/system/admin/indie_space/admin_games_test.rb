# frozen_string_literal: true

require "application_system_test_case"

module Admin
  module IndieSpace
    class AdminGamesTest < ApplicationSystemTestCase
      include System::Admin::GameData

      setup { sign_in admin_users(:admin) }

      test "lists every game" do
        create_two_games
        listed = [ games(:indie_game).name, "遠古神話", "九日" ]

        visit admin_indie_space_games_path

        listed.each { |name| assert_text name }
      end

      test "edits a game" do
        game = games(:indie_game)

        visit edit_admin_indie_space_game_path(game)
        fill_in "indie_space_game_name", with: "New Game Name"
        attach_file "indie_space_game_thumbnail", file_fixture("TGDF.png")
        click_on "更新獨立遊戲"

        assert_text "New Game Name"
      end

      test "deletes a game" do
        game = create_game("遠古神話", team: "玄武工作室")

        visit admin_indie_space_games_path
        click_on_row game.name, "刪除"

        assert_no_text game.name
      end

      private

      def game_class = ::IndieSpace::Game
    end
  end
end
