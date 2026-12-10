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
    assert_includes response.body, "### 09:00 - 09:30 開幕演講"
    assert_includes response.body, "- 場地: Main Hall"
    assert_includes response.body, "- 議程 ID: #{@session.id}"
    assert_includes response.body, "- 講者: [範例講者](http://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md)"
    assert_includes response.body, "- 標籤: 遊戲設計"
  end

  test "lists speakers with links to their Markdown pages" do
    get "/speakers.md"

    assert_includes response.body, "- [範例講者](http://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md): 遊戲設計師"
  end

  test "writes a speaker with their sessions and descriptions" do
    get "/speakers/sample-speaker.md"

    assert_includes response.body, "# 範例講者"
    assert_includes response.body, "### 開幕演講"
    assert_includes response.body, "- 時間: Day 1 (#{days(:day_one).date}) 09:00 - 09:30（台北時間，UTC+08:00）\n- 場地: Main Hall\n"
    assert_includes response.body, "- 講者: [範例講者](http://#{TEST_SITE_DOMAIN}/speakers/sample-speaker.md)"
    assert_includes response.body, "- 語言: 中文\n"
    assert_includes response.body, "Opening **talk**"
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

  test "answers Markdown to an agent that ranks it above HTML" do
    get "/", headers: { "Accept" => "text/markdown, text/html, */*" }

    assert_equal "text/markdown", response.media_type
    assert_equal "Accept", response.headers["Vary"]
    assert_includes response.body, "## 購票與售價"
  end

  test "keeps HTML for browsers and for pages without Markdown" do
    get "/speakers/sample-speaker", headers: { "Accept" => "text/html, text/markdown;q=0.5, */*" }
    assert_equal "text/html", response.media_type

    get "/sponsors", headers: { "Accept" => "text/markdown, */*" }
    assert_equal "text/html", response.media_type
  end
end
