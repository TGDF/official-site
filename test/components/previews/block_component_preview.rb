# frozen_string_literal: true

# @display theme front
class BlockComponentPreview < ViewComponent::Preview
  def default
    render(BlockComponent.new(block: Block.new(component_type: :text, content: "<p>Night market opens at 18:00.</p>")))
  end
end
