# frozen_string_literal: true

# A content block on the night market page: rich text, or a Twitch player. The caller spaces the blocks.
class BlockComponent < ViewComponent::Base
  with_collection_parameter :block

  delegate_missing_to :@block

  def initialize(block:)
    super()
    @block = block
  end

  def type_class
    "#{component_type}-block"
  end

  def channel
    @block.content.to_plain_text
  end

  def player_url
    "https://player.twitch.tv/?#{{ channel:, parent: request.host }.to_query}"
  end
end
