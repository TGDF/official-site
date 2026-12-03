# frozen_string_literal: true

# @display theme front
class SliderItemComponentPreview < ViewComponent::Preview
  def default
    render(SliderItemComponent.new(slider: with_image(Slider.new(interval: 5000), :image)))
  end

  private

  # The record is never saved, so its image is a bundled asset instead of an upload.
  def with_image(record, field)
    record.tap { |r| r.define_singleton_method(:"#{field}_url") { |*| "logo.png" } }
  end
end
