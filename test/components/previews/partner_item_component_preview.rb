# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# A partner in its level: a card of the logo, the name linking to the partner and the description.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/partner_group_component.html.erb
class PartnerItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A sponsor with a logo, a link and a description.
  def default
    render_in_group(sponsor("Studio", "<p>A game studio.</p>"))
  end

  # A sponsor with no description: the card shows its logo and name only.
  def without_description
    render_in_group(sponsor("遊戲開發者聯合工作室股份有限公司", nil))
  end

  private

  def sponsor(name, description)
    with_image(Sponsor.new(name:, url: "#", description:), :logo)
  end

  def render_in_group(item)
    level = SponsorLevel.new(name: "鑽石級合作夥伴").tap { |group| group.sponsors << item }
    render_with_template(template: "partner_item_component_preview/default", locals: { level: })
  end
end
