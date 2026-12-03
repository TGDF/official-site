# frozen_string_literal: true

require "test_helper"

module Admin
  class InvalidFormsTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "refuses to create a game without a name" do
      post admin_indie_space_games_path, params: { indie_space_game: { name: "", team: "獨立工作室" } }

      assert_rejected ::IndieSpace::Game, :name
    end

    test "creates no game from a refused form" do
      assert_no_difference -> { ::IndieSpace::Game.count } do
        post admin_indie_space_games_path, params: { indie_space_game: { name: "" } }
      end
    end

    test "refuses to blank the name of a game" do
      patch admin_indie_space_game_path(games(:indie_game)), params: { indie_space_game: { name: "" } }

      assert_rejected ::IndieSpace::Game, :name
    end

    private

    # The form comes back with the message the model gives the attribute.
    def assert_rejected(model, attribute, type = :blank, **options)
      errors = model.new.errors

      assert_response :unprocessable_content
      assert_select "li", text: errors.full_message(attribute, errors.generate_message(attribute, type, options))
    end
  end
end
