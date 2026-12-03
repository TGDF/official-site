# frozen_string_literal: true

# The carousel at the top of a page. A page without slides of its own shows no carousel.
class SliderComponent < ViewComponent::Base
  def initialize(id:, sliders:)
    super()
    @id = id
    @sliders = sliders.to_a
  end

  def render?
    @sliders.any?
  end

  def options
    {
      loop: @sliders.size > 1,
      autoplay: {
        delay: 5000,
        disableOnInteraction: false,
        pauseOnMouseEnter: true
      }
    }
  end
end
