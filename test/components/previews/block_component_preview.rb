# frozen_string_literal: true

# @display theme front
# A content block on the night market page, at the full width of the page container: rich
# text, or a Twitch live player across the full width at 16:9, never under the 300px Twitch
# needs to autoplay.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/night_market/index.html.erb
class BlockComponentPreview < ViewComponent::Preview
  # A text block showing its rich text.
  def default
    render(BlockComponent.new(block: Block.new(component_type: :text, content: "<p>Night market opens at 18:00.</p>")))
  end

  # A Twitch live block embedding the player of the channel named in its content.
  def twitch_live
    render(BlockComponent.new(block: Block.new(component_type: :twitch_live, content: "tgdf_tw")))
  end

  # A text block in the admin theme, where the type differs.
  # @display theme admin
  def admin
    render(BlockComponent.new(block: Block.new(component_type: :text, content: "<p>Night market opens at 18:00.</p>")))
  end
end
