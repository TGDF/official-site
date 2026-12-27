# frozen_string_literal: true

# Slider: the carousel at the top of the home, indie space and night market pages, on ui-sdk Carousel. Each slide shows for its own
# interval: the carousel starts at the first slide's, and the slide-interval glue sets the next
# slide's as the page changes. `variant` is the size the year's slides are drawn at. A page without slides shows its Hero instead.
class SliderComponent < ViewComponent::Base
  include LooksHelper

  # The interval a slide without its own shows for, as the slider's column defaults to.
  DEFAULT_INTERVAL = 5000

  def initialize(id:, sliders:, variant: :large)
    super()
    @id = id
    @sliders = sliders.to_a
    @variant = variant
  end

  private

  def loop?
    @sliders.size > 1
  end

  def interval_of(slider)
    slider.interval || DEFAULT_INTERVAL
  end
end
