# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  module IndieSpace
    class AdminGamesWithJavaScriptTest < JavaScriptSystemTestCase
      setup { sign_in admin_users(:admin) }

      test "adds a game" do
        visit new_admin_indie_space_game_path
        fill_in "indie_space_game_name", with: "Example"
        fill_in_rich_text "indie_space_game_description", with: "Example Description"
        fill_in "indie_space_game_team", with: "Team"
        attach_file_to "indie_space_game_thumbnail", "TGDF.png"
        click_on "新增獨立遊戲"

        assert_table text: "Example"
      end

      test "edits a game" do
        game = games(:indie_game)

        visit edit_admin_indie_space_game_path(game)
        fill_in "indie_space_game_name", with: "New Game Name"
        attach_file_to "indie_space_game_thumbnail", "TGDF.png"
        click_on "更新獨立遊戲"

        assert_text "New Game Name"
      end
    end
  end
end
