# frozen_string_literal: true

require "test_helper"

class MarkdownPagesTest < ActionDispatch::IntegrationTest
  setup do
    @session = sessions(:keynote)
    @session.update!(description: "<p>Opening <strong>talk</strong></p>", language: :ZH, tags: [ tags(:game_design) ],
                     speakers: [ speakers(:speaker) ])
    slot = Slot.create!(day: days(:day_one), starts_at: "09:00", ends_at: "09:30", room_ids: [ rooms(:main_hall).id ])
    @session.update!(slot:)
  end

  test "writes the agenda as Markdown in Taipei time" do
    get "/agenda.md"

    assert_equal "text/markdown", response.media_type
    assert_includes response.body, "時間皆為台北時間（Asia/Taipei，UTC+08:00）"
    assert_includes response.body, "### 09:00–09:30 開幕演講"
    assert_includes response.body, "- 場地: Main Hall"
    assert_includes response.body, "- 議程 ID: #{@session.id}"
    assert_includes response.body, "- 講者: [範例講者](http://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md)"
    assert_includes response.body, "- 標籤: 遊戲設計"
  end

  test "writes the call for proposals instead of the agenda while the agenda takes proposals" do
    sites(:main).update!(agenda_status: "call_for_submissions", cfp_form_url: "https://form.example/cfp")

    get "/agenda.md"

    assert_includes response.body, "[投稿表單](https://form.example/cfp)"
    assert_not_includes response.body, "開幕演講"
  end

  test "writes the year's events with their full dates and places" do
    SubEvent.create!(name: "線上直播", order: 2)
    SubEvent.create!(name: "實體論壇", location: "TICC", starts_on: "2025-07-09", ends_on: "2025-07-10", order: 1)

    get "/index.md"

    days = [ "2025-07-09", "2025-07-10" ].map { I18n.l(it.to_date, format: :long) }.join(" – ")
    assert_includes response.body, "## 活動資訊\n\n- 實體論壇: #{days}, TICC\n- 線上直播: 日期未定\n"
  end

  test "lists speakers with links to their Markdown pages" do
    get "/speakers.md"

    assert_includes response.body, "- [範例講者](http://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md): 遊戲設計師"
  end

  test "writes a speaker with their sessions and descriptions" do
    get "/speakers/sample-speaker.md"

    assert_includes response.body, "# 範例講者"
    assert_includes response.body, "### 開幕演講"
    assert_includes response.body, "- 時間: Day 1 (#{days(:day_one).date}) 09:00–09:30（台北時間，UTC+08:00）\n- 場地: Main Hall\n"
    assert_includes response.body, "- 講者: [範例講者](http://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md)"
    assert_includes response.body, "- 語言: 中文\n"
    assert_includes response.body, "Opening **talk**"
  end

  test "loads a speaker's sessions together instead of one by one" do
    second = Session.create!(subject: "閉幕座談", description: "<p>Closing</p>", speakers: [ speakers(:speaker) ],
                             tags: [ tags(:game_design) ])
    second.update!(slot: Slot.create!(day: days(:day_one), starts_at: "17:00", ends_at: "17:30", room_ids: [ rooms(:main_hall).id ]))

    [ "/speakers/sample-speaker.md", "/speakers/sample-speaker" ].each do |path|
      assert_queries_match(/"(session_id|slot_id)" = \$\d/, count: 0) { get path }
    end
    assert_includes response.body, "閉幕座談"
  end

  test "writes published news only" do
    news(:published).update!(content: "<p>Tickets on sale</p>")

    get "/news.md"
    assert_includes response.body, "[報名開始](http://#{TEST_SITE_DOMAIN}/news/registration-opens.md)"
    assert_not_includes response.body, "議程草稿"

    get "/news/registration-opens.md"
    assert_includes response.body, "Tickets on sale"
  end

  test "writes the code of conduct in the requested language" do
    get "/en/code_of_conduct.md"

    assert_includes response.body, "Code of Conduct"
    assert_includes response.body, "[coc-help@tgdf.tw](mailto:coc-help@tgdf.tw)"
    assert_includes response.body, "## Session Entry & Exit Rules"
    assert_not_includes response.body, "<"
  end

  test "writes the home page with the passes when the year lists no plans" do
    sites(:main).update!(ticket_personal_price: 1200, ticket_buy_link: "https://tickets.example/buy")

    get "/index.md"

    assert_includes response.body, "## 購票與售價"
    assert_includes response.body, "- NTD $1200"
    assert_includes response.body, "(https://tickets.example/buy)"
  end

  test "writes the home page with the year's plans instead of passes" do
    Plan.create!(name: "Volunteer", content: "<p>Join the crew</p>", button_label: "Apply", button_target: "https://apply.example")
    Plan.create!(name: "Streaming", button_label: "Closed")

    get "/index.md"

    assert_includes response.body, "## 如何參與"
    assert_includes response.body, "### Volunteer"
    assert_includes response.body, "[Apply](https://apply.example)"
    assert_includes response.body, "### Streaming\n\nClosed\n"
    assert_not_includes response.body, "購票與售價"
  end

  test "says what a new year has still to announce" do
    SubEvent.destroy_all
    Plan.destroy_all
    get "/index.md"

    assert_includes response.body, "- 活動日期: 日期未定"
    assert_includes response.body, "票券尚未公布"
    assert_not_includes response.body, "NTD $0"

    sites(:main).update!(agenda_status: "call_for_submissions", indie_spaces_status: "call_for_submissions")
    { "/agenda.md" => "投稿尚未開始", "/indie_spaces.md" => "報名尚未開始" }.each do |page, sentence|
      get page

      assert_includes response.body, sentence
      assert_not_includes response.body, "]()"
    end
  end

  test "writes only the dates and the call for proposals on the home page while the year only calls for proposals" do
    sites(:main).update!(**only_proposals, cfp_form_url: "https://form.example/cfp",
                         cfp_description: "<p>Send your talk</p>")

    get "/index.md"

    assert_includes response.body, "## 活動資訊\n\n- 活動日期: 日期未定"
    assert_includes response.body, "Send your talk\n\n[投稿表單](https://form.example/cfp)"
    assert_not_includes response.body, "購票與售價"
    assert_not_includes response.body, "合作夥伴"
  end

  test "writes the partners under their levels" do
    sponsors(:partner).update!(description: "<p>Engine maker</p>")

    get "/sponsors.md"

    assert_includes response.body, "## 範例等級\n\n### [範例夥伴](https://partner.example.com)\n\nEngine maker"
  end

  test "writes the indie games, or the form while the year takes applications" do
    games(:indie_game).update!(website: "https://game.example", video: "https://video.example", description: "<p>A puzzle</p>")

    get "/indie_spaces.md"
    assert_includes response.body, "## [獨立遊戲](https://game.example)\n\n- 團隊: 獨立工作室\n- 影片: https://video.example\n\nA puzzle"
    assert_not_includes response.body, "夜市遊戲"

    sites(:main).update!(indie_spaces_status: "call_for_submissions", indie_space_form_url: "https://form.example")
    get "/indie_spaces.md"
    assert_includes response.body, "[報名表單](https://form.example)"
    assert_not_includes response.body, "獨立遊戲]"
  end

  test "writes the night market blocks and games" do
    sites(:main).update!(night_market_status: "open")
    blocks(:night_market_text).update!(content: "<p>Open at dusk</p>")
    Block.create!(page: :night_market, language: "zh-TW", component_type: :twitch_live, content: "tgdf_official", order: 1)

    get "/night_market.md"

    assert_includes response.body, "Open at dusk\n\n[Twitch tgdf_official](https://www.twitch.tv/tgdf_official)"
    assert_includes response.body, "## 夜市遊戲\n\n- 團隊: 夜市工作室"
  end

  test "lists the partners on the home page" do
    get "/index.md"

    assert_includes response.body, "## 合作夥伴\n\n- [範例夥伴](https://partner.example.com)"
  end

  test "answers Markdown to an agent that ranks it above HTML" do
    get "/", headers: { "Accept" => "text/markdown, text/html, */*" }

    assert_equal "text/markdown", response.media_type
    assert_equal "Accept", response.headers["Vary"]
    assert_includes response.body, "## 如何參與"
  end

  test "points agents from a page's HTML to its Markdown and to the API catalog" do
    get "/en/speakers/sample-speaker"

    markdown = "http://#{TEST_SITE_DOMAIN}/en/speakers/sample-speaker.md"
    assert_includes response.headers["Link"], %(<#{markdown}>; rel="alternate"; type="text/markdown")
    assert_includes response.headers["Link"], %(<http://#{TEST_SITE_DOMAIN}/.well-known/api-catalog>; rel="api-catalog")
    assert_dom "head link[rel=alternate][type='text/markdown'][href=?]", markdown
  end

  test "keeps HTML for browsers and for pages without Markdown" do
    get "/speakers/sample-speaker", headers: { "Accept" => "text/html, text/markdown;q=0.5, */*" }
    assert_equal "text/html", response.media_type

    host! Settings.site.default_domain
    get "/admin/sign_in", headers: { "Accept" => "text/markdown, */*" }
    assert_response :success
    assert_equal "text/html", response.media_type
    assert_nil response.headers["Link"].to_s[/text\/markdown/]
  end

  test "refuses an Accept header Rails cannot parse" do
    get "/", headers: { "Accept" => "application/vnd.openxmlformats-officedocument.*, */*" }

    assert_response :not_acceptable
  end
end
