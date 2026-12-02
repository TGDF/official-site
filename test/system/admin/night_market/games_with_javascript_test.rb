# frozen_string_literal: true

require "javascript_system_test_case"

module Admin
  module NightMarket
    class GamesWithJavaScriptTest < JavaScriptSystemTestCase
      setup { sign_in_through_form }

      test "adds a game" do
        visit_admin "新增", group: "遊戲夜市"
        fill_in_form :night_market_game, name: "遠古神話", description: "2015 年銘傳大學學生作品", team: "玄武工作室"
        attach_in_form :night_market_game, thumbnail: "TGDF.png"
        submit_with "新增夜市遊戲"

        assert_css "tr td", text: "遠古神話"
      end
    end
  end
end
