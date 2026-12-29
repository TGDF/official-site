# frozen_string_literal: true

require "test_helper"

class AdminServerTest < ActiveSupport::TestCase
  include McpCalls

  test "reads the tickets of a year that has not opened them, and says so" do
    sites(:main).update!(tickets_status: "closed", ticket_personal_price: 2800)

    assert_match(/\A> 開放狀態: 關閉 \(closed\)\n\n/, answer("tickets"))
    assert_includes answer("tickets"), "2800"
    assert call_result(PublicServer.build(site: sites(:main)), "tickets")["isError"]
  end

  test "tells an agent that what it reads may not be public yet" do
    server = AdminServer.build

    assert_includes server.instructions, "whether public yet or not"
    assert_includes server.instructions, "Call events first"
    assert_includes list(server).find { |tool| tool["name"] == "news" }["description"], "drafts included"
    assert_not_includes list(PublicServer.build(site: nil)).pluck("description").join, "drafts"
  end

  test "lists every speaker with their sessions while they are to be announced" do
    sites(:main).update!(speakers_status: "to_be_announced")
    sessions(:keynote).update!(speakers: [ speakers(:speaker) ], description: "<p>Opening</p>")

    list = answer("speakers")

    assert_includes list, "開放狀態: 尚未公布 (to_be_announced)"
    assert_includes list, "- [範例講者](https://#{TEST_SITE_DOMAIN}/admin/speakers/sample-speaker/edit): 遊戲設計師（slug: sample-speaker）"
    assert_includes list, "  - 議程: 開幕演講（ID: #{sessions(:keynote).id}, 尚未排入）"
  end

  test "gives a speaker with the time and rooms of a session whose agenda is not public" do
    sites(:main).update!(speakers_status: "closed", agenda_status: "to_be_announced")
    sessions(:keynote).update!(speakers: [ speakers(:speaker) ], description: "<p>Opening</p>", slot: slot("09:00", "09:30"))

    speaker = answer("speakers", action: "get", slug: "sample-speaker")

    assert_includes speaker, "# 範例講者"
    assert_includes speaker, "### 開幕演講\n\n- ID: #{sessions(:keynote).id}\n- 時段: Day 1 (2026-07-16) 09:00–09:30"
    assert_includes speaker, "- 場地: Main Hall"
    assert_includes speaker, "Opening"
  end

  test "lists the empty slots and the unscheduled sessions of an agenda that still takes proposals" do
    sites(:main).update!(agenda_status: "call_for_submissions", speakers_status: "closed")
    sessions(:keynote).update!(speakers: [ speakers(:speaker) ], description: "<p>Opening</p>", slot: slot("09:00", "09:30"))
    slot("10:00", "10:30")
    slot("08:30", "09:00", title: "報到")
    talk = Session.create!(subject: "閉幕座談", description: "<p>Closing</p>")

    agenda = answer("agenda")

    assert_match(/### 08:30–09:00 報到.+### 09:00–09:30 開幕演講.+### 10:00–10:30 尚無議程/m, agenda)
    assert_includes agenda, "- 講者: 範例講者（slug: sample-speaker）"
    assert_match(/## 尚未排入\n\n- 閉幕座談（ID: #{talk.id}, 還沒有講者）\n  - 尚無英文: 主題, 描述\Z/, agenda)
  end

  test "gives a session with its speakers while neither is public" do
    sites(:main).update!(agenda_status: "closed", speakers_status: "to_be_announced")
    sessions(:keynote).update!(speakers: [ speakers(:speaker) ], description: "<p>Opening</p>")

    session = answer("agenda", action: "get", id: sessions(:keynote).id)

    assert_includes session, "- 時段: 尚未排入"
    assert_includes session, "- 講者: 範例講者（slug: sample-speaker）"
    assert_includes session, "Opening"
  end

  test "reads the drafts among the news, each with its status, and no deleted article" do
    sites(:main).update!(news_status: "closed")
    news(:published).update_columns(status: "deleted")

    list = answer("news")

    assert_includes list, "- [議程草稿](https://#{TEST_SITE_DOMAIN}/admin/news/agenda-draft/edit)（slug: agenda-draft, 草稿, "
    assert_not_includes list, "報名開始"
    assert_includes answer("news", action: "get", slug: "agenda-draft"), "# 議程草稿\n\n- slug: agenda-draft\n- 狀態: 草稿"
    assert call_result(AdminServer.build, "news", event: TEST_SITE_DOMAIN, action: "get", slug: "registration-opens")["isError"]
  end

  test "names the fields that have no English, whatever language it answers in" do
    speakers(:speaker).update!(name_en: "Sample Speaker", description: "<p>講者介紹</p>", description_en: "<p></p>")
    sessions(:keynote).update!(description: "<p>Opening</p>", description_en: "<p>Opening</p>", slot: slot("09:00", "09:30"))

    %w[zh-TW en].each do |locale|
      assert_includes answer("speakers", locale:), "\n  - 尚無英文: 職稱, 簡介\n"
      assert_includes answer("speakers", action: "get", slug: "sample-speaker", locale:), "\n- 尚無英文: 職稱, 簡介\n"
      assert_includes answer("agenda", locale:), "\n- 尚無英文: 主題"
      assert_match(/\[報名開始\].+\n  - 尚無英文: 標題, 內容$/, answer("news", locale:))
    end

    # Without a title in either language there is nothing to translate.
    speakers(:speaker).update!(title: nil, description_en: "<p>Bio</p>")
    assert_not_includes answer("speakers"), "尚無英文"
  end

  private

  def slot(starts_at, ends_at, **) = Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: [ rooms(:main_hall).id ], **)

  def answer(name, **) = call(AdminServer.build, name, event: TEST_SITE_DOMAIN, **)
end
