# frozen_string_literal: true

# @logical_path organisms
# @display theme front
# The carousel at the top of the home, indie space and night market pages, on ui-sdk Carousel. Each
# slide shows for its own interval. A page without slides shows the default slide.
#
# - Level: Organism
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb, app/views/indie_spaces/index.html.erb, app/views/night_market/index.html.erb
class SliderComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A site's own slides, played in a loop, each for its own interval.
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
    Array.new(count) { |index| with_image(Slider.new(interval: 5000 + (index * 2000)), :image) }
  end
end
