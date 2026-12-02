# frozen_string_literal: true

require "test_helper"

class StreamingTrackComponentTest < ViewComponent::TestCase
  test "shows the track name" do
    site = create(:site)
    with_request_url("/") { render_inline(StreamingTrackComponent.new(track: 1, site:)) }

    assert_text "議程軌一"
  end
end
