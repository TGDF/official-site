# frozen_string_literal: true

# @display theme front
# A sponsor's logo on the home page, linking to the sponsor.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/pages/index/_partner.html.erb
class PartnerLogoComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A sponsor logo linking to the sponsor.
  def default
    render(PartnerLogoComponent.new(partner: with_image(Sponsor.new(name: "Studio", url: "#"), :logo)))
  end
end
