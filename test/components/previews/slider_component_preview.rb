# frozen_string_literal: true

# @display theme front
# The carousel at the top of the home, indie space and night market pages. A page without slides shows the default slide.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb, app/views/indie_spaces/index.html.erb, app/views/night_market/index.html.erb
class SliderComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A site's own slides, played in a loop.
  def default
    render(SliderComponent.new(id: "slider", sliders: slides(2)))
  end

  # A page without slides of its own, which shows the default slide.
  def without_slides
    render(SliderComponent.new(id: "slider", sliders: []))
  end

  # A single slide, which stays still.
  def single
    render(SliderComponent.new(id: "slider", sliders: slides(1)))
  end

  private

  def slides(count)
    Array.new(count) { with_image(Slider.new(interval: 5000), :image) }
  end
end
