# frozen_string_literal: true

require "test_helper"

class PartnerItemComponentTest < ViewComponent::TestCase
  setup do
    item = Sponsor.create!(name: "唯晶科技", url: "https://www.winkingworks.com/zh-TW/",
                           description: "<p>贊助 <strong>說明</strong></p>",
                           level: sponsor_levels(:platinum), logo: fixture_file_upload("TGDF.png"))
    with_request_url("/") { render_inline(PartnerItemComponent.new(item:)) }
  end

  test "shows the partner logo" do
    assert_selector "img"
  end

  test "links the partner name" do
    assert_link "唯晶科技"
  end

  test "renders the description as rich text" do
    assert_selector ".trix-content strong", text: "說明"
  end
end
