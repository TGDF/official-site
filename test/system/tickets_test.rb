# frozen_string_literal: true

require "application_system_test_case"

class TicketsTest < ApplicationSystemTestCase
  test "shows the tickets information" do
    sites(:main).update!(ticket_personal_price: 1000)

    visit "/"

    assert_text "購票與售價"
  end

  test "shows the streaming information when streaming is enabled" do
    sites(:main).update!(streaming_enabled: true)

    visit "/"

    assert_text "線上直播"
  end
end
