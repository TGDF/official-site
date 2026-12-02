# frozen_string_literal: true

module System
  module Admin
    # Creates games of the including test's game_class, so each game section shares one setup.
    module GameData
      def create_game(name, team:)
        game_class.create!(name:, description: "範例遊戲", team:, thumbnail: fixture_file_upload("TGDF.png"))
      end

      def create_two_games
        create_game "遠古神話", team: "玄武工作室"
        create_game "九日", team: "赤燭"
      end
    end
  end
end
