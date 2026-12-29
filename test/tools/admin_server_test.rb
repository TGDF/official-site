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

  private

  def answer(name, **) = call(AdminServer.build, name, event: TEST_SITE_DOMAIN, **)
end
