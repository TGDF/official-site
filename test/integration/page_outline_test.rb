# frozen_string_literal: true

require "test_helper"

# Every front page opens its outline with one h1 and goes down one level at a time.
class PageOutlineTest < ActionDispatch::IntegrationTest
  setup do
    sites(:main).update!(night_market_status: "open")
    sessions(:keynote).update!(speakers: [ speakers(:speaker) ])
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ rooms(:main_hall).id ],
                 session_id: sessions(:keynote).id)
  end

  {
    "home" => "/", "news" => "/news", "speakers" => "/speakers", "agenda" => "/agenda",
    "sponsors" => "/sponsors", "indie spaces" => "/indie_spaces", "night market" => "/night_market",
    "code of conduct" => "/code_of_conduct"
  }.each do |name, path|
    test "the #{name} page has one h1 and skips no heading level" do
      get path

      assert_outline
    end
  end

  test "a news article has one h1 and skips no heading level" do
    get "/news/#{news(:published).slug}"

    assert_outline
  end

  test "a speaker page has one h1 and skips no heading level" do
    get "/speakers/#{speakers(:speaker).slug}"

    assert_outline
  end

  private

  def assert_outline
    levels = response.parsed_body.css("h1, h2, h3, h4, h5, h6").map { |heading| heading.name[1].to_i }

    assert_equal 1, levels.count(1), "headings: #{levels}"
    assert_equal 1, levels.first, "headings: #{levels}"
    levels.each_cons(2) { |above, below| assert_operator below, :<=, above + 1, "headings: #{levels}" }
  end
end
