# frozen_string_literal: true

require "test_helper"

class StreamingTrackComponentTest < ViewComponent::TestCase
  test "shows the track name and the way to it" do
    render_track Site.new(streaming_track_1_url: "https://watch.example")

    assert_text "議程軌一"
    assert_link "前往參與", href: "https://watch.example"
  end

  test "says its link is to be announced in place of a button that opens nothing" do
    render_track Site.new

    assert_text "議程軌一"
    assert_text "連結尚未公布"
    assert_no_selector "a, button"
  end

  private

  def render_track(site)
    with_request_url("/") { render_inline(StreamingTrackComponent.new(track: 1, site:)) }
  end
end
