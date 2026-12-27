# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# A partner's logo in its frame, alone or linking to the partner.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/pages/index/_partner.html.erb, PartnerItemComponent
class PartnerLogoComponentPreview < ViewComponent::Preview
  include PreviewImages

  # In a partner's record.
  def default
    render(PartnerLogoComponent.new(item: partner))
  end

  # Alone in the home page's grid.
  def linked
    render(PartnerLogoComponent.new(item: partner, linked: true))
  end

  private

  def partner = with_image(Sponsor.new(name: "Studio", url: "#"), :logo)
end
