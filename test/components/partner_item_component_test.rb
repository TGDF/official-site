# frozen_string_literal: true

require "test_helper"

class PartnerItemComponentTest < ViewComponent::TestCase
  test "draws the partner logo at its variant size" do
    render_item

    assert_selector "img[width='288'][height='128']"
  end

  test "stretches its one link, the name, over the card" do
    render_item

    assert_selector "article.relative a", count: 1
    assert_selector "a[data-stretched]", text: "唯晶科技"
  end

  test "leaves out the description a partner does not have" do
    render_item(description: nil)

    assert_no_selector ".prose"
  end

  test "renders the description as rich text" do
    render_item

    assert_selector ".trix-content strong", text: "說明"
  end

  test "puts a wide one's logo beside its text" do
    render_item(wide: true)

    assert_empty ApplicationController.helpers.look(:partner_item, wide: true).split - page.find("article")[:class].split
  end

  private

  def render_item(description: "<p>贊助 <strong>說明</strong></p>", **)
    item = Sponsor.create!(name: "唯晶科技", url: "https://www.winkingworks.com/zh-TW/", description:,
                           level: sponsor_levels(:platinum), logo: fixture_file_upload("TGDF.png"))
    with_request_url("/") { render_inline(PartnerItemComponent.new(item:, **)) }
  end
end
