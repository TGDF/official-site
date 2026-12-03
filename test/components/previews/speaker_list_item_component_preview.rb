# frozen_string_literal: true

# @display theme front
class SpeakerListItemComponentPreview < ViewComponent::Preview
  def default
    render(SpeakerListItemComponent.new(speaker: with_image(Speaker.new(name: "John", title: "Sr. Game Engineer"), :avatar)))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
