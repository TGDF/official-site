# frozen_string_literal: true

# @display theme front
class SliderItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  def default
    render(SliderItemComponent.new(slider: with_image(Slider.new(interval: 5000), :image)))
  end
end
