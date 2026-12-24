# frozen_string_literal: true

require "test_helper"

class PartnerItemComponentTest < ViewComponent::TestCase
  test "draws the partner logo at its variant size, at the start of its column" do
    render_item

    assert_selector "img[width='270'][height='120'][alt='唯晶科技']"
    assert_no_selector "img.mx-auto"
  end

  test "links the partner name" do
    render_item

    assert_link "唯晶科技"
  end

  test "leaves out the description a partner does not have" do
    render_item(description: nil)

    assert_no_selector ".prose"
  end

  test "renders the description as rich text" do
    render_item

    assert_selector ".trix-content strong", text: "說明"
  end

  private

  def render_item(description: "<p>贊助 <strong>說明</strong></p>")
    item = Sponsor.create!(name: "唯晶科技", url: "https://www.winkingworks.com/zh-TW/", description:,
                           level: sponsor_levels(:platinum), logo: fixture_file_upload("TGDF.png"))
    with_request_url("/") { render_inline(PartnerItemComponent.new(item:)) }
  end
end
