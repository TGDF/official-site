# frozen_string_literal: true

# @display theme front
class SliderComponentPreview < ViewComponent::Preview
  def default
    render(SliderComponent.new(id: "slider", sliders: Slider.none))
  end
end
