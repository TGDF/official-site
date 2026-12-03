# frozen_string_literal: true

require "test_helper"

class PlanListComponentTest < ViewComponent::TestCase
  test "lists the passes under the ticket heading" do
    render_inline(PlanListComponent.new(site: Site.new(ticket_personal_price: 1000)))

    assert_selector "section#ticket h2", text: "購票與售價"
    assert_text "一般票"
  end

  test "lists the streaming tracks while streaming is on" do
    site = Site.new(streaming_enabled: true, streaming_track_1_url: "https://live.example")
    render_inline(PlanListComponent.new(site:))

    assert_selector "h2", text: "線上直播"
  end

  test "shows given plans under the participate heading" do
    render_inline(PlanListComponent.new(site: Site.new)) { "Volunteer" }

    assert_selector "h2", text: "如何參與"
    assert_text "Volunteer"
  end
end
