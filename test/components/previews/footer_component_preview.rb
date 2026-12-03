# frozen_string_literal: true

# @display theme front
class FooterComponentPreview < ViewComponent::Preview
  def default
    render(FooterComponent.new)
  end
end
