# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# A partner's logo alone at 160px, linking to the partner.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/pages/index/_partner.html.erb
class PartnerLogoComponentPreview < ViewComponent::Preview
  include PreviewImages

  # One logo.
  def default
    render(PartnerLogoComponent.new(item: with_image(Sponsor.new(name: "Studio", url: "#"), :logo)))
  end
end
