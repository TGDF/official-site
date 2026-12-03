# frozen_string_literal: true

require "test_helper"

class SliderComponentTest < ViewComponent::TestCase
  test "shows a default slide without sliders" do
    render_inline(SliderComponent.new(id: "slider", sliders: Slider.none))

    assert_selector "section#slider[data-controller=carousel] .swiper-slide img", count: 1
  end

  test "loops through more than one slide" do
    2.times { Slider.create!(language: :"zh-TW", page: :home, interval: 3000, image: fixture_file_upload("slide_1.jpg")) }
    render_inline(SliderComponent.new(id: "slider", sliders: Slider.all))

    assert_selector ".swiper-slide[data-swiper-autoplay='3000']", count: 2
    assert_includes page.find("section")["data-carousel-options-value"], '"loop":true'
  end
end
