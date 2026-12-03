# frozen_string_literal: true

# @display theme front
# One slide of the carousel: its image, shown for its own interval.
#
# - Level: Part of Slider
# - Kind: Domain
# - Used in: app/components/slider_component.html.erb
class SliderItemComponentPreview < ViewComponent::Preview
  include PreviewImages

  # A slide with its image, drawn the full width of the carousel.
  def default
    render_with_template(locals: { slider: with_image(Slider.new(interval: 5000), :image) })
  end
end
