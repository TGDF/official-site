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

  private

  def slot(starts_at, ends_at, **) = Slot.create!(day: days(:day_one), starts_at:, ends_at:, room_ids: [ rooms(:main_hall).id ], **)

  def answer(name, **) = call(AdminServer.build, name, event: TEST_SITE_DOMAIN, **)
end
