# frozen_string_literal: true

# @display theme front
class PartnerGroupComponentPreview < ViewComponent::Preview
  def default
    level = SponsorLevel.new(name: "鑽石級合作夥伴")
    level.sponsors << with_image(Sponsor.new(name: "Studio", url: "#", description: "<p>A game studio.</p>"), :logo)
    render(PartnerGroupComponent.new(group: level))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
