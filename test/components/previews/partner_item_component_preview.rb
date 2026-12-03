# frozen_string_literal: true

# @display theme front
class PartnerItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    render(PartnerItemComponent.new(item: with_image(Sponsor.new(name: "Studio", url: "#", description: "<p>A game studio.</p>"), :logo)))
  end
end
