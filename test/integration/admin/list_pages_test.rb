# frozen_string_literal: true

require "test_helper"

module Admin
  # Every admin index is the List template: the model's name as the page's one h1, its records in a
  # table, and an empty state offering the first record when there are none.
  class ListPagesTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    {
      Block => :admin_blocks_path, MenuItem => :admin_menu_items_path, News => :admin_news_index_path,
      Session => :admin_sessions_path, Slider => :admin_sliders_path,
      Speaker => :admin_speakers_path, SponsorLevel => :admin_sponsor_levels_path, Sponsor => :admin_sponsors_path,
      Tag => :admin_tags_path, ::IndieSpace::Game => :admin_indie_space_games_path,
      ::NightMarket::Game => :admin_night_market_games_path
    }.each do |model, path|
      test "titles the #{model.model_name.human} list with one h1 above its table" do
        get public_send(path)

        assert_list_page model
      end
    end

    test "titles the site, administrator and passkey lists, which live off the sites, with one h1" do
      host! Settings.site.default_domain

      { Site => admin_sites_path, AdminUser => admin_users_path, WebauthnCredential => admin_passkeys_path }.each do |model, path|
        get path

        assert_list_page model
      end
    end

    test "titles the plan list with one h1 above its table" do
      Plan.create!(name: "個人票")
      get admin_plans_path

      assert_list_page Plan
    end

    test "titles the event list with one h1 above its table" do
      SubEvent.create!(name: "實體論壇")

      get admin_sub_events_path

      assert_list_page SubEvent
    end

    test "offers the first event in place of an empty table" do
      get admin_sub_events_path

      assert_select "[data-empty] a[href='#{new_admin_sub_event_path}']", text: "新增活動資訊"
    end

    test "offers the first record in place of an empty table" do
      Plan.delete_all
      get admin_plans_path

      assert_select "table", count: 0
      assert_select "[data-empty]", text: /還沒有方案/ do
        assert_select "a[href='#{new_admin_plan_path}']", text: "新增方案"
      end
    end

    test "puts the new passkey action beside the title" do
      host! Settings.site.default_domain
      get admin_passkeys_path

      assert_select "a[href='#{new_admin_user_passkey_path}']", text: "新增通行金鑰"
    end

    test "links each game row to its own kind of game" do
      game = ::NightMarket::Game.create!(name: "九日", description: "範例遊戲", team: "赤燭",
                                       thumbnail: fixture_file_upload("TGDF.png"))
      get admin_night_market_games_path

      assert_select "a[href='#{edit_admin_night_market_game_path(game)}']", text: "九日"
    end

    private

    def assert_list_page(model)
      levels = response.parsed_body.css("main h1, main h2, main h3, main h4").map { |heading| heading.name[1].to_i }

      assert_equal [ 1 ], levels, "headings: #{levels}"
      assert_select "main h1", text: model.model_name.human
      assert_select "main table tbody tr"
    end
  end
end
