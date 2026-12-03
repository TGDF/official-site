# frozen_string_literal: true

require "test_helper"

class SliderComponentTest < ViewComponent::TestCase
  test "shows the default slide without slides of its own" do
    render_inline(SliderComponent.new(id: "slider", sliders: Slider.none))

    assert_selector "section#slider .swiper-slide img.w-full[src*='slide_1']", count: 1
  end

  test "loops through more than one slide, each at its own interval and drawn full width" do
    2.times { Slider.create!(language: :"zh-TW", page: :home, interval: 3000, image: fixture_file_upload("slide_1.jpg")) }
    render_inline(SliderComponent.new(id: "slider", sliders: Slider.all))

    assert_selector "section#slider[data-controller=carousel] .swiper-slide[data-swiper-autoplay='3000'] img.w-full", count: 2
    assert_includes page.find("section")["data-carousel-options-value"], '"loop":true'
  end

  test "asks the database for the slides once" do
    Slider.create!(language: :"zh-TW", page: :home, image: fixture_file_upload("slide_1.jpg"))
    queries = []
    callback = ->(*, payload) { queries << payload[:sql] if payload[:sql].include?('FROM "sliders"') }
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
      render_inline(SliderComponent.new(id: "slider", sliders: Slider.all))
    end

    assert_equal 1, queries.size, queries.join("\n")
  end
end
