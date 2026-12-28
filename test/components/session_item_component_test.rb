# frozen_string_literal: true

require "test_helper"

class SessionItemComponentTest < ViewComponent::TestCase
  setup do
    @session = sessions(:keynote)
  end

  test "titles the session at the page's subtitle size" do
    render_inline(SessionItemComponent.new(session: @session))

    assert_empty look(:heading, size: :sm).split - page.find("article h3", text: "開幕演講")[:class].split
  end

  test "runs on its day, at its date, time and rooms, or TBA before it has a slot" do
    @session.slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00")
    @session.slot.rooms.build(name: "201")
    render_inline(SessionItemComponent.new(session: @session))

    assert_selector "article p", text: "Day 2"
    assert_equal({ "calendar" => "7/16（週四）", "clock" => "11:00–12:00", "map-pin" => "201" }, facts)

    render_inline(SessionItemComponent.new(session: Session.new(subject: "TBD")))

    assert_text "TBA"
    assert_empty facts
  end

  test "says so when it takes every room of the venue" do
    rooms = %w[201 202].map { |name| Room.new(name:) }
    @session.slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00", rooms:)
    render_inline(SessionItemComponent.new(session: @session, rooms:))

    assert_equal "全場", facts["map-pin"]
  end

  test "names its rooms when it leaves one of the venue's out" do
    rooms = %w[201 202 203].map { |name| Room.new(name:) }
    @session.slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00", rooms: rooms.first(2))
    render_inline(SessionItemComponent.new(session: @session, rooms:))

    assert_equal "201, 202", facts["map-pin"]
  end

  test "keeps its day, time and rooms back while they are to be announced" do
    @session.assign_attributes(language: "EN", translated_language: "ZH", translated_type: "subtitle")
    @session.slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00")
    @session.slot.rooms.build(name: "201")
    render_inline(SessionItemComponent.new(session: @session, tba: true))

    assert_selector "article p", text: "TBA"
    assert_selector "article h3", text: "開幕演講"
    assert_equal %w[languages], facts.keys
    assert_no_text "Day 2"

    markdown = ApplicationController.new.tap { it.request = vc_test_request }.render_to_string(SessionItemComponent.new(session: @session, tba: true), formats: :md, layout: false)
    assert_includes markdown, "- 時間: TBA"
    assert_not_includes markdown, "201"
  end

  test "names every language a session can be given in" do
    Session.languages.each_key do |language|
      @session.language = language
      markdown = ApplicationController.new.tap { it.request = vc_test_request }.render_to_string(SessionItemComponent.new(session: @session), formats: :md, layout: false)

      assert_match(/^- 語言: \p{Han}+/, markdown)
    end
  end

  test "names its languages and how it is interpreted" do
    @session.assign_attributes(language: "EN", translated_language: "ZH", translated_type: "subtitle")
    render_inline(SessionItemComponent.new(session: @session))

    assert_equal "EN → ZH 演講附帶中文字幕", facts["languages"]
  end

  test "names a language without interpretation only when it is not the page's" do
    { "zh-TW" => { "ZH" => nil, "EN" => "英文" }, "en" => { "ZH" => "Mandarin/Chinese", "EN" => nil } }.each do |locale, names|
      names.each do |language, name|
        @session.assign_attributes(language:, translated_language: nil)
        I18n.with_locale(locale) { render_inline(SessionItemComponent.new(session: @session)) }

        if name then assert_equal name, facts["languages"]
        else assert_nil facts["languages"]
        end
      end
    end
  end

  test "lists its tags" do
    @session.tags << tags(:game_design)
    render_inline(SessionItemComponent.new(session: @session))

    assert_selector "article p", text: "遊戲設計"
  end

  private

  # Each fact by the icon before it.
  def facts = page.all("article p:has(svg)").to_h { |fact| [ fact.find("svg")["data-icon"], fact.text.strip ] }

  def look(...) = ApplicationController.helpers.look(...)
end
