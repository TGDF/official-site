# frozen_string_literal: true

# @display theme front
class PartnerItemComponentPreview < ViewComponent::Preview
  def default
    render(PartnerItemComponent.new(item: with_image(Sponsor.new(name: "Studio", url: "#", description: "<p>A game studio.</p>"), :logo)))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
