# frozen_string_literal: true

require "test_helper"

class BlockComponentTest < ViewComponent::TestCase
  test "renders a text block" do
    render_block build(:text_block, content: "Hello World")

    assert_selector ".text-block"
  end

  test "shows the text block content" do
    render_block build(:text_block, content: "Hello World")

    assert_text "Hello World"
  end

  test "embeds twitch for a twitch live block" do
    render_block build(:twitch_live_block, content: "tgdf_offical")

    assert_selector "#twitch-embed"
  end

  private

  def render_block(block)
    with_request_url("/") { render_inline(BlockComponent.new(block:)) }
  end
end
