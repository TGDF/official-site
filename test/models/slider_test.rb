# frozen_string_literal: true

require "test_helper"

class SliderTest < ActiveSupport::TestCase
  test "requires an image" do
    slider = Slider.new(image: nil)

    assert_not slider.valid?
    assert slider.errors.added?(:image, :blank)
  end
end
