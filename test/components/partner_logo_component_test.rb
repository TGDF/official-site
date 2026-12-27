# frozen_string_literal: true

require "test_helper"

class PartnerLogoComponentTest < ViewComponent::TestCase
  setup do
    item = Sponsor.create!(name: "唯晶科技", url: "https://www.winkingworks.com/zh-TW/", description: "<p>贊助說明</p>",
                           level: sponsor_levels(:platinum), logo: fixture_file_upload("TGDF.png"))
    with_request_url("/") { render_inline(PartnerLogoComponent.new(item:, linked: true)) }
  end

  test "draws the whole logo in the box every partner takes" do
    assert_selector "a img[width='288'][height='128'][alt='唯晶科技']"
  end

  test "links to the partner by its name" do
    assert_link "唯晶科技", href: "https://www.winkingworks.com/zh-TW/"
  end

  test "leaves the name and description out" do
    assert_no_selector "article, h3, .prose"
  end
end
