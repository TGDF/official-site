# frozen_string_literal: true

require "test_helper"

module Admin
  # Every change that goes through says so, named by what it changed, so a list page or a form
  # that comes back unchanged still tells the administrator the save worked.
  class ChangeNoticesTest < ActionDispatch::IntegrationTest
    setup { sign_in admin_users(:admin) }

    # The record a year's admin edits, and one attribute its form sends back unchanged.
    RECORDS = {
      news: -> { [ news(:published), :title ] },
      speaker: -> { [ speakers(:speaker), :name ] },
      sponsor: -> { [ sponsors(:partner), :name ] },
      sponsor_level: -> { [ sponsor_levels(:platinum), :name ] },
      tag: -> { [ tags(:game_design), :name ] },
      block: -> { [ blocks(:night_market_text), :order ] },
      slider: -> { [ sliders(:home_slide), :interval ] },
      plan: -> { [ Plan.create!(name: "早鳥票"), :name ] },
      sub_event: -> { [ SubEvent.create!(name: "實體論壇"), :name ] },
      menu_item: -> { [ menu_items(:hidden_link), :name ] },
      session: -> { [ sessions(:keynote), :subject ] },
      indie_space_game: -> { [ games(:indie_game), :name ] },
      night_market_game: -> { [ games(:night_market_game), :name ] }
    }.freeze

    RECORDS.each do |key, find|
      test "says a #{key} was updated" do
        record, attribute = instance_exec(&find)
        patch polymorphic_path([ :admin, record ]), params: { key => { attribute => record.public_send(attribute) } }

        assert_notice "已更新#{record.model_name.human}"
      end

      test "says a #{key} was deleted" do
        record, = instance_exec(&find)
        delete polymorphic_path([ :admin, record ])

        assert_notice "已刪除#{record.model_name.human}"
      end
    end

    test "says a tag was created" do
      post admin_tags_path, params: { tag: { name: "敘事" } }

      assert_notice "已新增標籤"
    end

    test "says the year's options were updated on the page that edits them" do
      patch admin_options_path, params: { site: { name: sites(:main).name } }

      assert_redirected_to edit_admin_options_path
      assert_notice "已更新網站"
    end

    test "says the indie space was updated on the page that edits it" do
      patch admin_indie_space_path, params: { site: { indie_space_description: "<p>介紹</p>" } }

      assert_redirected_to edit_admin_indie_space_path
      assert_notice "已更新網站"
    end

    test "says a year's site was updated and deleted from the site list" do
      host! "admin.example.localhost"
      patch admin_site_path(sites(:other)), params: { site: { name: "Other Site" } }
      assert_notice "已更新網站"

      delete admin_site_path(sites(:other))
      assert_notice "已刪除網站"
    end

    private

    def assert_notice(message)
      assert_response :redirect
      assert_equal message, flash[:notice]
    end
  end
end
