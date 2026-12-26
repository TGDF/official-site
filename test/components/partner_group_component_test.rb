# frozen_string_literal: true

require "test_helper"

class PartnerGroupComponentTest < ViewComponent::TestCase
  setup do
    @group = SponsorLevel.create!(name: "媒體夥伴")
  end

  test "shows the group name" do
    render_group

    assert_selector "h2", text: "媒體夥伴"
  end

  test "gives a partner alone in its level the whole row" do
    create_partner("唯晶科技")
    render_group

    assert_selector WIDE, count: 1
  end

  test "sets partners side by side, but one with a long description" do
    create_partner("唯晶科技")
    create_partner("赤燭遊戲", description: "<p>#{'說明' * 201}</p>")
    render_group

    assert_selector WIDE, count: 1, text: "赤燭遊戲"
    assert_link "唯晶科技"
  end

  WIDE = "div.lg\\:col-span-2 > article"

  private

  def create_partner(name, description: "<p>說明</p>")
    Sponsor.create!(name:, url: "https://example.com", description:, level: @group, logo: fixture_file_upload("TGDF.png"))
  end

  def render_group
    with_request_url("/") { render_inline(PartnerGroupComponent.new(group: @group.reload)) }
  end
end
