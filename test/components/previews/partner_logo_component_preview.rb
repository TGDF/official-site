# frozen_string_literal: true

# @display theme front
# A sponsor's logo on the home page, linking to the sponsor. The home page's partner section sets the logos
# in a grid of one, two and, from lg, six columns, where each logo is drawn 160px wide.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/pages/index/_partner.html.erb
class PartnerLogoComponentPreview < ViewComponent::Preview
  include PreviewImages

  # Sponsor logos in the home page's partner grid, each linking to its sponsor.
  def default
    partners = Array.new(6) { |index| with_image(Sponsor.new(name: "Studio #{index + 1}", url: "#"), :logo) }
    render_with_template(locals: { partners: })
  end
end
