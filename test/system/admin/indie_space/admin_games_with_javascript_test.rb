# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  module IndieSpace
    class AdminGamesWithJavaScriptTest < JavaScriptSystemTestCase
      setup { sign_in create(:admin_user) }

      test "adds a game" do
        visit new_admin_indie_space_game_path
        fill_in "indie_space_game_name", with: "Example"
        fill_in_rich_text "indie_space_game_description", with: "Example Description"
        fill_in "indie_space_game_team", with: "Team"
        attach_file "indie_space_game_thumbnail", file_fixture("TGDF.png")
        click_on "新增獨立遊戲"

        assert_table text: "Example"
      end
    end
  end
end
