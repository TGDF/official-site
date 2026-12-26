# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# A sponsor level on the sponsors page: its name as a section header, then its sponsors two to a row, one alone taking a whole row.
# The page stacks the levels in its container.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/sponsors/index.html.erb
class PartnerGroupComponentPreview < ViewComponent::Preview
  include PreviewImages

  # Two levels with their sponsors, as the sponsors page stacks them.
  def default
    diamond = level("鑽石級合作夥伴", sponsor("Studio", "A game studio."), sponsor("Engine", "A game engine maker."))
    gold = level("金級合作夥伴", sponsor("遊戲開發者聯合工作室股份有限公司", "一家獨立遊戲工作室。"))
    render_on_page(diamond, gold)
  end

  # A level with no sponsors yet, which shows its name only.
  def without_sponsors
    render_on_page(level("金級合作夥伴"))
  end

  private

  def level(name, *sponsors)
    SponsorLevel.new(name:).tap { |level| level.sponsors.push(*sponsors) }
  end

  def sponsor(name, description)
    with_image(Sponsor.new(name:, url: "#", description: "<p>#{description}</p>"), :logo)
  end

  def render_on_page(*levels)
    render_with_template(template: "partner_group_component_preview/sponsors", locals: { levels: })
  end
end
