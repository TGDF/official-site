# frozen_string_literal: true

require "test_helper"

class SpeakerListItemComponentTest < ViewComponent::TestCase
  test "draws the speaker item" do
    speaker = Speaker.create!(name: "詹承翰", slug: "component-speaker", description: "<p>講者介紹</p>",
                              avatar: fixture_file_upload("Aotoki.jpg"))
    with_request_url("/") { render_inline(SpeakerListItemComponent.new(speaker:)) }

    assert_link "詹承翰"
  end
end
