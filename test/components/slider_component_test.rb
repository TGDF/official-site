# frozen_string_literal: true

require "test_helper"

class SliderComponentTest < ViewComponent::TestCase
  test "shows the default slide without slides of its own" do
    render_inline(SliderComponent.new(id: "slider", sliders: Slider.none))

    assert_selector "ui-carousel#slider[aria-label]:not([loop]) ui-carousel-item img.w-full[src*='slide_1']", count: 1
  end

  test "loops through more than one slide, starting at the first slide's interval" do
    sliders = [ 3000, 8000 ].map { |interval| Slider.create!(language: :"zh-TW", page: :home, interval:, image: fixture_file_upload("slide_1.jpg")) }
    render_inline(SliderComponent.new(id: "slider", sliders:))

    assert_selector "ui-carousel#slider[loop][default-playing][interval='3000'][data-controller=slide-interval]"
    assert_selector "ui-carousel-item[data-slide-interval-target=slide] img.w-full", count: 2
    assert_equal %w[3000 8000], page.all("ui-carousel-item").map { |item| item["data-interval"] }
  end

  test "keeps a single slide still" do
    slider = Slider.create!(language: :"zh-TW", page: :home, image: fixture_file_upload("slide_1.jpg"))
    render_inline(SliderComponent.new(id: "slider", sliders: [ slider ]))

    assert_selector "ui-carousel#slider:not([loop])[interval='5000'] ui-carousel-item", count: 1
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
