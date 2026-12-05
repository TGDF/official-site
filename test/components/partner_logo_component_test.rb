# frozen_string_literal: true

require "test_helper"

class PartnerLogoComponentTest < ViewComponent::TestCase
  test "draws the partner item's logo layout" do
    partner = Sponsor.create!(name: "唯晶科技", url: "https://www.winkingworks.com/zh-TW/",
                              level: sponsor_levels(:platinum), logo: fixture_file_upload("TGDF.png"))
    with_request_url("/") { render_inline(PartnerLogoComponent.new(partner:)) }

    assert_link "唯晶科技", href: "https://www.winkingworks.com/zh-TW/"
  end
end
