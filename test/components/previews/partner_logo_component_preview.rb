# frozen_string_literal: true

# @display theme front
class PartnerLogoComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    render(PartnerLogoComponent.new(partner: with_image(Sponsor.new(name: "Studio", url: "#"), :logo)))
  end
end
