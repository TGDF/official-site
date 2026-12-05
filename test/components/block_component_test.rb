# frozen_string_literal: true

require "test_helper"

class BlockComponentTest < ViewComponent::TestCase
  test "renders a text block" do
    render_block build_block("text", "Hello World")

    assert_selector "section[data-testid=text-block]"
  end

  test "shows the text block content" do
    render_block build_block("text", "Hello World")

    assert_text "Hello World"
  end

  test "embeds twitch for a twitch live block" do
    render_block build_block("twitch_live", "tgdf_offical")

    assert_selector "iframe[title='Twitch tgdf_offical'][src*='channel=tgdf_offical']"
  end

  test "gives each twitch player its own id" do
    blocks = [ build_block("twitch_live", "tgdf_offical"), build_block("twitch_live", "tgdf_tw") ]
    blocks.each.with_index(1) { |block, id| block.id = id }
    with_request_url("/") { render_inline(BlockComponent.with_collection(blocks)) }

    assert_equal 2, page.all("iframe").map { |iframe| iframe[:id] }.uniq.size
  end

  private

  def build_block(component_type, content)
    Block.new(page: "night_market", language: "zh-TW", component_type:, content:)
  end

  def render_block(block)
    with_request_url("/") { render_inline(BlockComponent.new(block:)) }
  end
end
