# frozen_string_literal: true

# @display theme front
class PartnerLogoComponentPreview < ViewComponent::Preview
  def default
    render(PartnerLogoComponent.new(partner: with_image(Sponsor.new(name: "Studio", url: "#"), :logo)))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
