# frozen_string_literal: true

require "test_helper"

class PublicServerTest < ActiveSupport::TestCase
  test "lists the years and asks for one on the apex" do
    tools = list(apex)

    assert_equal %w[events tickets agenda speakers news code_of_conduct], tools.pluck("name")
    assert tools.all? { |tool| tool.dig("annotations", "readOnlyHint") }
    assert_equal [ "event" ], tools.find { |tool| tool["name"] == "agenda" }.dig("inputSchema", "required")
    assert_includes call(apex, "events"), "- #{TEST_SITE_DOMAIN}: Main Site"
  end

  test "serves its own year on a year host without naming one" do
    tools = list(year)

    assert_equal %w[tickets agenda speakers news code_of_conduct], tools.pluck("name")
    assert tools.none? { |tool| tool.dig("inputSchema", "properties", "event") }
    assert_includes call(year, "speakers"), "[範例講者](https://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md)"
  end

  test "answers for the year the apex call names" do
    assert_includes call(apex, "speakers", event: TEST_SITE_DOMAIN), "範例講者"
    assert_not_includes call(apex, "speakers", event: sites(:other).domain), "範例講者"
  end

  test "points an unknown year to the events tool" do
    result = call_result(apex, "agenda", event: "unknown.example.localhost")

    assert result["isError"]
    assert_includes result.dig("content", 0, "text"), "Call the events tool"
  end

  test "answers in the language asked for" do
    speakers(:speaker).update!(name_en: "Sample Speaker")

    assert_includes call(year, "speakers", locale: "en"),
                    "[Sample Speaker](https://#{TEST_SITE_DOMAIN}/en/speakers/sample-speaker.md)"
  end

  test "gives a speaker, a session and a published article by their ids" do
    session = sessions(:keynote)
    session.update!(speakers: [ speakers(:speaker) ], description: "<p>Opening</p>")

    assert_includes call(year, "speakers", action: "get", slug: "sample-speaker"), "### 開幕演講"
    assert_includes call(year, "agenda", action: "get", id: session.id), "- 時間: TBA"
    assert_includes call(year, "news", action: "get", slug: "registration-opens"), "# 報名開始"
  end

  test "loads a speaker's sessions together instead of one by one" do
    slot = ->(starts_at, ends_at) { Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: [ rooms(:main_hall).id ]) }
    sessions(:keynote).update!(speakers: [ speakers(:speaker) ], tags: [ tags(:game_design) ], slot: slot.call("09:00", "09:30"))
    Session.create!(subject: "閉幕座談", description: "<p>Closing</p>", speakers: [ speakers(:speaker) ],
                    slot: slot.call("17:00", "17:30"))

    assert_queries_match(/"(session_id|slot_id)" = \$\d/, count: 0) do
      assert_includes call(year, "speakers", action: "get", slug: "sample-speaker"), "- 場地: Main Hall"
    end
  end

  test "points a missing or unknown id back to list" do
    [ [ "news", { action: "get", slug: "agenda-draft" } ], [ "speakers", { action: "get" } ],
      [ "agenda", { action: "get", id: 0 } ] ].each do |name, arguments|
      result = call_result(year, name, **arguments)

      assert result["isError"], name
      assert_includes result.dig("content", 0, "text"), "action list", name
    end
  end

  test "lists published news only" do
    news = call(year, "news")

    assert_includes news, "[報名開始](https://#{TEST_SITE_DOMAIN}/news/registration-opens.md)"
    assert_not_includes news, "議程草稿"
  end

  test "reads tickets, the agenda and the code of conduct" do
    assert_includes call(year, "tickets"), "## 如何參與"
    assert_includes call(year, "agenda"), "時間皆為台北時間"
    assert_includes call(year, "code_of_conduct"), "coc-help@tgdf.tw"
  end

  test "reads the streams of a year held online, not its passes" do
    sites(:main).update!(ticket_personal_price: 2800, streaming_enabled: true, streaming_track_1_url: "https://live.example")
    tickets = call(year, "tickets")

    assert_includes tickets, "## 線上直播"
    assert_match(%r{### 議程軌一\n\n.+\n\n\[前往參與\]\(https://live\.example\)}, tickets)
    assert_includes tickets, "### 議程軌二\n\n連結尚未公布"
    assert_not_includes tickets, "2800"
  end

  test "answers only the code of conduct while the year only calls for proposals" do
    sites(:main).update!(**only_proposals)

    [ [ "tickets", {} ], [ "agenda", {} ], [ "agenda", { action: "get", id: sessions(:keynote).id } ],
      [ "speakers", {} ], [ "speakers", { action: "get", slug: "sample-speaker" } ], [ "news", {} ],
      [ "news", { action: "get", slug: "registration-opens" } ] ].each do |name, arguments|
      result = call_result(year, name, **arguments)

      assert result["isError"], name
      assert_includes result.dig("content", 0, "text"), "The #{name} section of #{TEST_SITE_DOMAIN} is not open yet.", name
    end
    assert_includes call(year, "code_of_conduct"), "coc-help@tgdf.tw"
  end

  test "says what is still to be announced without giving it" do
    sites(:main).update!(speakers_status: "to_be_announced", agenda_status: "to_be_announced")

    assert_includes call(year, "speakers"), "講者名單尚未公布"
    assert_includes call(year, "agenda"), "議程尚未公布"
    [ [ "speakers", { slug: "sample-speaker" } ], [ "agenda", { id: sessions(:keynote).id } ] ].each do |name, arguments|
      result = call_result(year, name, action: "get", **arguments)

      assert result["isError"], name
      assert_includes result.dig("content", 0, "text"), "The #{name} of #{TEST_SITE_DOMAIN} is still to be announced."
    end
  end

  test "keeps a session's speakers back until they are announced" do
    SessionSpeaker.create!(session: sessions(:keynote), speaker: speakers(:speaker))
    assert_includes call(year, "agenda", action: "get", id: sessions(:keynote).id), "範例講者"

    sites(:main).update!(speakers_status: "to_be_announced")
    assert_not_includes call(year, "agenda", action: "get", id: sessions(:keynote).id), "範例講者"
  end

  test "gives the call for proposals instead of the agenda while the agenda takes proposals" do
    sites(:main).update!(agenda_status: "call_for_submissions", cfp_form_url: "https://form.example/cfp")

    assert_includes call(apex, "agenda", event: TEST_SITE_DOMAIN), "[投稿表單](https://form.example/cfp)"
  end

  private

  def apex = PublicServer.build(site: nil)

  def year = PublicServer.build(site: sites(:main))

  def list(server) = rpc(server, "tools/list").dig("result", "tools")

  def call(server, name, **arguments) = call_result(server, name, **arguments).dig("content", 0, "text")

  def call_result(server, name, **arguments) = rpc(server, "tools/call", name:, arguments:)["result"]

  def rpc(server, method, params = {})
    JSON.parse(server.handle_json({ jsonrpc: "2.0", id: 1, method:, params: }.to_json))
  end
end
