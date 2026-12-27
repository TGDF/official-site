# frozen_string_literal: true

require "test_helper"

module Agenda
  class PanelComponentTest < ViewComponent::TestCase
    setup do
      @day = days(:day_one)
      @rooms = [ 1, 2 ].map { |order| Room.create!(name: "R#{order}", order:) }
      @art = Tag.create!(name: "視覺")
    end

    test "offers each kind's options with how many sessions they hold, the most common first" do
      place "09:00", "ZH", [ @art ]
      place "10:00", "EN", [ tags(:game_design) ], translated_language: "ZH"
      place "11:00", "JP", [ tags(:game_design) ]

      render_panel

      assert_equal %w[R1 R2], options("room")
      assert_equal [ "中文 2", "英文 1", "日文 1" ], options("language")
      assert_equal [ "遊戲設計 2", "視覺 1" ], options("tag")
    end

    test "leaves out a kind with one option" do
      place "09:00", "ZH", [ @art ]
      @rooms = @rooms.first(1)
      place "10:00", "EN", [ @art ]

      render_panel

      assert_equal [ "language" ], page.all("ui-toggle-group", visible: :all).map { _1["data-kind"] }
    end

    test "opens at the favourites, without tabs, when there is nothing to pick" do
      place "09:00", "ZH", [ @art ]
      @rooms = @rooms.first(1)

      render_panel

      assert_selector "ui-dialog-trigger", count: 1, text: "我的收藏", visible: :all
      assert_no_selector "ui-segmented-control", visible: :all
      assert_equal %w[favorites], page.all("[data-page]:not([hidden])", visible: :all).map { _1["data-page"] }.uniq
    end

    test "lists every session by day and time, hidden until it is kept" do
      place "10:00", "ZH", [ @art ]
      place "09:00", "ZH", [ @art ]
      Slot.create!(day: @day, starts_at: "12:00", ends_at: "13:00", room_ids: @rooms.map(&:id), title: "午餐")

      Slot.create!(day: @day, starts_at: "09:00", ends_at: "09:30", room_ids: [ @rooms.last.id ], session: Session.create!(subject: "同時", description: "介紹", language: "ZH"))

      render_panel

      rows = page.all("li[data-agenda-favorites-target=row][hidden]", visible: :all)
      assert_equal [ "09:00–09:30 R1", "09:00–09:30 R2", "10:00–10:30 R1" ], rows.map { _1.first("p span", visible: :all).text(:all) }
      assert_equal rows.map { "#session-#{_1['data-session']}" }, rows.map { _1.find("h4 a", visible: :all)[:href] }
    end

    test "keeps only the jump when no session is placed" do
      @rooms = @rooms.first(1)

      render_panel

      assert_selector "[data-agenda-now-target=jump][hidden] button", text: "跳到現在", visible: :all
      assert_no_selector "ui-dialog", visible: :all
    end

    private

    def place(starts_at, language, tags, **attributes)
      session = Session.create!(subject: starts_at, description: "介紹", language:, tags:, **attributes)
      Slot.create!(day: @day, starts_at:, ends_at: starts_at.sub("00", "30"), room_ids: [ @rooms.first.id ], session:)
    end

    def render_panel = render_inline(PanelComponent.new(days: Day.with_schedule.where(id: @day), rooms: @rooms))

    def options(kind) = page.all("ui-toggle-group[data-kind=#{kind}] button", visible: :all).map { _1.text(:all).squish }
  end
end
