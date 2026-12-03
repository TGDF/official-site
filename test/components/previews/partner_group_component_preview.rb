# frozen_string_literal: true

# @display theme front
class PartnerGroupComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    level = SponsorLevel.new(name: "鑽石級合作夥伴")
    level.sponsors << with_image(Sponsor.new(name: "Studio", url: "#", description: "<p>A game studio.</p>"), :logo)
    render(PartnerGroupComponent.new(group: level))
  end
end
