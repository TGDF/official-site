# frozen_string_literal: true

# @display theme front
# A partner, laid out for where it is shown. As a card in its level: the logo, the name linking to the
# partner and the description. As a logo on the home page: the logo alone at 160px, linking to the
# partner, in a grid of one, two and, from lg, six columns.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/components/partner_group_component.html.erb (card), app/views/pages/index/_partner.html.erb (logo)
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

  # Sponsor logos alone in the home page's partner grid, each linking to its sponsor.
  def logos
    partners = Array.new(6) { |index| sponsor("Studio #{index + 1}", nil) }
    render_with_template(template: "partner_item_component_preview/logos", locals: { partners: })
  end

  # A sponsor card in the admin theme, where the primary colour and the type differ.
  # @display theme admin
  def admin
    render_in_group(sponsor("Studio", "<p>A game studio.</p>"))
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
