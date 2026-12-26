# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# A partner in its level: the logo hung off the corner of a quiet card, the name linking to the partner
# and the description.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/partner_group_component.html.erb
class PartnerItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A sponsor with a logo, a link and a description; a wide one takes the whole row of its level.
  # @param wide toggle
  def default(wide: false)
    render(PartnerItemComponent.new(item: sponsor("Studio", "<p>A game studio.</p>"), wide:))
  end

  # A sponsor with no description: the card shows its logo and name only.
  def without_description
    render(PartnerItemComponent.new(item: sponsor("遊戲開發者聯合工作室股份有限公司", nil)))
  end

  private

  def sponsor(name, description)
    with_image(Sponsor.new(name:, url: "#", description:), :logo)
  end
end
