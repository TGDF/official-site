# frozen_string_literal: true

# @display theme front
# A sponsor level on the sponsors page: its name as a band, then a card for each of its sponsors.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/sponsors/index.html.erb
class PartnerGroupComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A level with its sponsors.
  def default
    level = SponsorLevel.new(name: "鑽石級合作夥伴")
    level.sponsors << sponsor("Studio", "A game studio.") << sponsor("Engine", "A game engine maker.")
    render(PartnerGroupComponent.new(group: level))
  end

  # A level with no sponsors yet, which shows its name only.
  def without_sponsors
    render(PartnerGroupComponent.new(group: SponsorLevel.new(name: "金級合作夥伴")))
  end

  private

  def sponsor(name, description)
    with_image(Sponsor.new(name:, url: "#", description: "<p>#{description}</p>"), :logo)
  end
end
