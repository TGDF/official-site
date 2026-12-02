# frozen_string_literal: true

require "application_system_test_case"

module Admin
  module IndieSpace
    class GamesTest < ApplicationSystemTestCase
      include System::Admin::GameData

      setup { sign_in_through_form }

      test "lists the games" do
        create_two_games

        visit admin_news_index_path
        click_admin_sidebar "列表", group: "獨立遊戲空間"

        assert_css "tr td", text: "遠古神話"
        assert_css "tr td", text: "九日"
      end

      test "edits a game" do
        create_game "遠古神話", team: "玄武工作室"

        visit_admin "列表", group: "獨立遊戲空間"
        click_on "遠古神話"
        fill_in_form :indie_space_game, name: "新紀元"
        submit_with "更新獨立遊戲"

        assert_css "tr td", text: "新紀元"
      end

      test "deletes a game" do
        create_game "遠古神話", team: "玄武工作室"

        visit_admin "列表", group: "獨立遊戲空間"
        click_on_row "遠古神話", "刪除"

        assert_no_css "tr td", text: "遠古神話"
      end

      private

      def game_class = ::IndieSpace::Game
    end
  end
end
