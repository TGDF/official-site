# frozen_string_literal: true

require "test_helper"

class SiteSectionsTest < ActionDispatch::IntegrationTest
  test "hides every section but the home page and the code of conduct while the year only calls for proposals" do
    sites(:main).update!(**only_proposals)

    %w[/news /news/registration-opens /speakers /speakers/sample-speaker /agenda /sponsors /indie_spaces
       /night_market].each do |path|
      [ path, "#{path}.md" ].each do |url|
        get url
        assert_response :not_found, url
      end
    end

    [ "/", "/index.md", "/code_of_conduct", "/code_of_conduct.md" ].each do |url|
      get url
      assert_response :success, url
    end
  end

  test "hides the indie space the year disables" do
    sites(:main).update!(indie_spaces_status: "closed")

    [ "/indie_spaces", "/indie_spaces.md" ].each do |url|
      get url
      assert_response :not_found, url
    end
  end

  test "hides the night market until the year enables it" do
    get "/night_market"
    assert_response :not_found

    sites(:main).update!(night_market_status: "open")
    get "/night_market"
    assert_response :success
  end

  test "opens a section whose content is to be announced without giving it" do
    sites(:main).update!(speakers_status: "to_be_announced", agenda_status: "to_be_announced")
    schedule_keynote

    [ [ "/speakers", "講者名單尚未公布", "範例講者" ], [ "/agenda", "議程尚未公布", "開幕演講" ] ].each do |path, notice, kept|
      [ path, "#{path}.md" ].each do |url|
        get url
        assert_includes response.body, notice, url
        assert_not_includes response.body, kept, url
      end
    end
    get "/speakers/sample-speaker"
    assert_response :not_found
  end

  test "keeps the speakers back on the agenda until they are announced" do
    schedule_keynote

    assert_kept_back(%w[/agenda /agenda.md], "範例講者", beside: "開幕演講", speakers_status: "to_be_announced")
  end

  test "keeps a session's time back on its speaker's page until the agenda is announced" do
    schedule_keynote

    assert_kept_back(%w[/speakers/sample-speaker /speakers/sample-speaker.md], "10:00", beside: "開幕演講", agenda_status: "to_be_announced")
  end

  test "leaves the sections the year closes off its home page" do
    assert_kept_back(%w[/ /index.md], "報名開始", beside: "台北遊戲開發者論壇", news_status: "closed")
    assert_kept_back(%w[/ /index.md], "如何參與", beside: "台北遊戲開發者論壇", tickets_status: "closed")
    assert_kept_back(%w[/ /index.md], sponsors(:partner).name, beside: "台北遊戲開發者論壇", sponsors_status: "closed")
  end

  private

  def schedule_keynote
    SessionSpeaker.create!(session: sessions(:keynote), speaker: speakers(:speaker))
    Slot.create!(day: days(:day_one), starts_at: "10:00", ends_at: "11:00", room_ids: [ rooms(:main_hall).id ],
                 session_id: sessions(:keynote).id)
  end

  # Each page gives the text while its section is open, and only what stands beside it under the status.
  def assert_kept_back(urls, text, beside:, **status)
    urls.each do |url|
      get url
      assert_includes response.body, text, url
    end
    sites(:main).update!(status)
    urls.each do |url|
      get url
      assert_not_includes response.body, text, url
      assert_includes response.body, beside, url
    end
  end
end
