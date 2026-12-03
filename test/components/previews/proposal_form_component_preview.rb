# frozen_string_literal: true

# @display theme front
class ProposalFormComponentPreview < ViewComponent::Preview
  def default
    render(ProposalFormComponent.new(src: "about:blank", description: "Send us your talk."))
  end
end
