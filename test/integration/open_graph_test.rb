# frozen_string_literal: true

require "test_helper"

class OpenGraphTest < ActionDispatch::IntegrationTest
  test "shares a speaker with the address of their avatar" do
    get speaker_path(lang: :en, id: speakers(:speaker))

    assert_image_address speakers(:speaker).avatar.variant(:v1)
  end

  test "shares a news post with the address of its thumbnail" do
    get news_path(lang: :en, id: news(:published))

    assert_image_address news(:published).thumbnail.variant(:large)
  end

  test "shares the home page with the address of each slide" do
    get root_path(lang: :en)

    assert_image_address sliders(:home_slide).image.variant(:legacy_large)
  end

  test "shares and shows the slides at 2:1 once the year chooses it" do
    sites(:main).update!(slider_two_to_one: true, night_market_enabled: true)
    { home: root_path(lang: :en), indie_spaces: indie_spaces_path(lang: :en), night_market: night_market_index_path(lang: :en) }.each do |page, path|
      slide = Slider.create!(language: :en, page:, image: fixture_file_upload("slide_1.jpg"))
      get path

      assert_image_address slide.image.variant(:large)
      assert_select "ui-carousel img[width='1920'][height='960']"
      assert_select "ui-carousel img[height='850']", count: 0
    end
  end

  private

  def assert_image_address(variant)
    addresses = response.parsed_body.css('meta[property="og:image"]').pluck("content")

    assert_includes addresses, polymorphic_url(variant)
  end
end
