# frozen_string_literal: true

require "test_helper"

module Admin
  class InvalidFormsTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    test "refuses to create a day without a label" do
      post admin_days_path, params: { day: { label: "" } }

      assert_rejected Day, :label
    end

    test "refuses to blank the label of a day" do
      patch admin_day_path(days(:day_one)), params: { day: { label: "" } }

      assert_rejected Day, :label
    end

    test "refuses to create a session without a subject" do
      post admin_sessions_path, params: { session: { subject: "", description: "<p>介紹</p>" } }

      assert_rejected Session, :subject
    end

    test "refuses to blank the subject of a session" do
      patch admin_session_path(sessions(:keynote)), params: { session: { subject: "" } }

      assert_rejected Session, :subject
    end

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

    test "refuses to create a menu item without a name" do
      post admin_menu_items_path, params: { menu_item: { name: "", link: "https://example.com", menu_id: "secondary" } }

      assert_rejected MenuItem, :name
    end

    test "refuses to blank the name of a menu item" do
      patch admin_menu_item_path(menu_items(:hidden_link)), params: { menu_item: { name: "" } }

      assert_rejected MenuItem, :name
    end

    test "refuses to create a news without a title" do
      post admin_news_index_path, params: { news: { title: "", content: "<p>內容</p>" } }

      assert_rejected News, :title
    end

    test "refuses to blank the title of a news" do
      patch admin_news_path(news(:published)), params: { news: { title: "" } }

      assert_rejected News, :title
    end

    test "refuses to create a plan without a name" do
      post admin_plans_path, params: { plan: { name: "" } }

      assert_rejected Plan, :name
    end

    test "refuses to blank the name of a plan" do
      patch admin_plan_path(Plan.create!(name: "一般票")), params: { plan: { name: "" } }

      assert_rejected Plan, :name
    end

    test "refuses to create a room without a name" do
      post admin_rooms_path, params: { room: { name: "" } }

      assert_rejected Room, :name
    end

    test "refuses to blank the name of a room" do
      patch admin_room_path(rooms(:main_hall)), params: { room: { name: "" } }

      assert_rejected Room, :name
    end

    test "refuses a room whose order another room of the year holds" do
      post admin_rooms_path, params: { room: { name: "Side Hall", order: rooms(:main_hall).order } }

      assert_rejected Room, :order, :taken, value: rooms(:main_hall).order
    end

    test "refuses to create a sponsor level without a name" do
      post admin_sponsor_levels_path, params: { sponsor_level: { name: "" } }

      assert_rejected SponsorLevel, :name
    end

    test "refuses to blank the name of a sponsor level" do
      patch admin_sponsor_level_path(sponsor_levels(:platinum)), params: { sponsor_level: { name: "" } }

      assert_rejected SponsorLevel, :name
    end

    test "refuses to create a slider without an image" do
      post admin_sliders_path, params: { slider: { language: "zh-TW", page: "home" } }

      assert_rejected Slider, :image
    end

    test "refuses to create a site without a name" do
      host! "admin.example.localhost"
      post admin_sites_path, params: { site: { name: "", domain: "new.example.localhost" } }

      assert_rejected Site, :name
    end

    test "refuses to blank the name of a site" do
      host! "admin.example.localhost"
      patch admin_site_path(sites(:other)), params: { site: { name: "" } }

      assert_rejected Site, :name
    end

    test "refuses a passkey without a name" do
      host! Settings.site.default_domain
      patch admin_passkey_path(webauthn_credentials(:admin_passkey)), params: { webauthn_credential: { name: "" } }

      assert_rejected WebauthnCredential, :name
    end

    test "refuses an administrator whose email is not an address" do
      host! "admin.example.localhost"
      post admin_users_path, params: { admin_user: { email: "editor" } }

      assert_rejected AdminUser, :email, :invalid
    end

    test "refuses a second administrator with the same email in other letter case" do
      host! "admin.example.localhost"
      post admin_users_path, params: { admin_user: { email: "ADMIN@example.com" } }

      assert_rejected AdminUser, :email, :taken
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
