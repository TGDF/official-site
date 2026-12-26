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

  test "runs at its day, time and rooms, or TBA before it has a slot" do
    @session.slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00")
    @session.slot.rooms.build(name: "201")
    render_inline(SessionItemComponent.new(session: @session))

    assert_equal [ "Day 2", "11:00 - 12:00", "201" ], page.all("article > p span").map(&:text)

    render_inline(SessionItemComponent.new(session: Session.new(subject: "TBD")))

    assert_text "TBA"
  end

  test "names its language and how it is translated" do
    @session.assign_attributes(language: "EN", translated_language: "ZH", translated_type: "subtitle")
    render_inline(SessionItemComponent.new(session: @session))

    assert_equal [ "EN → ZH", "演講附帶中文字幕" ], page.all("article div p > span").map(&:text)
  end

  test "says nothing of language when none is given" do
    @session.assign_attributes(language: nil, translated_language: nil)
    render_inline(SessionItemComponent.new(session: @session))

    assert_no_selector "article div p > span"
  end

  test "lists its tags" do
    @session.tags << tags(:game_design)
    render_inline(SessionItemComponent.new(session: @session))

    assert_selector "article p", text: "遊戲設計"
  end

  private

  def look(...) = ApplicationController.helpers.look(...)
end
