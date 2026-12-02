# frozen_string_literal: true

require "test_helper"

class PartnerGroupComponentTest < ViewComponent::TestCase
  test "shows the group name" do
    group = create(:sponsor_level, name: "媒體夥伴")
    with_request_url("/") { render_inline(PartnerGroupComponent.new(group:)) }

    assert_text "媒體夥伴"
  end
end
