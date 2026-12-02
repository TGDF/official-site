# frozen_string_literal: true

require "test_helper"

class PartnerLogoComponentTest < ViewComponent::TestCase
  setup do
    partner = create(:sponsor, name: "唯晶科技", url: "https://www.winkingworks.com/zh-TW/")
    with_request_url("/") { render_inline(PartnerLogoComponent.new(partner:)) }
  end

  test "shows the partner logo" do
    assert_selector "img"
  end

  test "links the partner" do
    assert_link
  end
end
