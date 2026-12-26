# frozen_string_literal: true

require "test_helper"

class SubEventListComponentTest < ViewComponent::TestCase
  test "names each event with its dates and its place" do
    render_list SubEvent.new(name: "實體論壇", location: "TICC", starts_on: "2025-07-09", ends_on: "2025-07-10")

    assert_selector "section[aria-label=活動資訊] dl dt", text: "實體論壇"
    assert_selector "dd", text: "7/9 – 7/10"
    assert_selector "time[datetime='2025-07-09']", text: "7/9"
    assert_selector "time[datetime='2025-07-10']", text: "7/10"
    assert_selector "dd", text: "TICC"
  end

  test "says a date is undecided and leaves out a missing place" do
    render_list SubEvent.new(name: "實體論壇")

    assert_selector "dd", count: 1, text: "日期未定"
  end

  test "leads to the tickets while they are on sale" do
    event = SubEvent.new(name: "實體論壇")
    render_list event, ticket_url: "https://ticket.example"

    assert_link "立即購票", href: "https://ticket.example"

    render_list event

    assert_no_link
  end

  test "says the dates are undecided for a year without events" do
    render_list

    assert_selector "section[aria-label=活動資訊] dt", text: "活動日期"
    assert_selector "dd", count: 1, text: "日期未定"
  end

  private

  def render_list(*sub_events, **) = render_inline(SubEventListComponent.new(sub_events:, **))
end
