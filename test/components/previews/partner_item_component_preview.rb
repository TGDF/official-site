# frozen_string_literal: true

# @display theme front
# A sponsor card in its level: the logo, the name linking to the sponsor and the description.
#
# - Level: Part of PartnerGroup
# - Kind: Domain
# - Used in: app/components/partner_group_component.html.erb
class PartnerItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A sponsor with a logo, a link and a description.
  def default
    item = with_image(Sponsor.new(name: "Studio", url: "#", description: "<p>A game studio.</p>"), :logo)
    render_with_template(locals: { item: })
  end
end
