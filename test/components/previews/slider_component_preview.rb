# frozen_string_literal: true

# @display theme front
# The carousel at the top of the home, indie space and night market pages.
#
# - Level: Element
# - Kind: Domain
# - Used in: app/views/pages/index.html.erb, app/views/indie_spaces/index.html.erb, app/views/night_market/index.html.erb
class SliderComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A site with no slides, which shows the default slide.
  def default
    render(SliderComponent.new(id: "slider", sliders: Slider.none))
  end

  # A site's own slides, played in a loop.
  def with_slides
    render(SliderComponent.new(id: "slider", sliders: slides(2)))
  end

  private

  # The component asks its slides whether any exist, which a list of unsaved records answers too.
  def slides(count)
    Array.new(count) { with_image(Slider.new(interval: 5000), :image) }.tap do |list|
      list.define_singleton_method(:exists?) { any? }
    end
  end
end
