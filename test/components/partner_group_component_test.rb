# frozen_string_literal: true

require "test_helper"

class PartnerGroupComponentTest < ViewComponent::TestCase
  test "shows the group name" do
    group = SponsorLevel.create!(name: "媒體夥伴")
    with_request_url("/") { render_inline(PartnerGroupComponent.new(group:)) }

    assert_selector "h2", text: "媒體夥伴"
  end
end
