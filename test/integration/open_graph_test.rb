# frozen_string_literal: true

require "test_helper"

class OpenGraphTest < ActionDispatch::IntegrationTest
  test "shares a speaker with the address of their avatar" do
    get speaker_path(lang: :en, id: speakers(:speaker))

    assert_image_address speakers(:speaker).avatar.variant(:v1_large)
  end

  test "shares a news post with the address of its thumbnail" do
    get news_path(lang: :en, id: news(:published))

    assert_image_address news(:published).thumbnail.variant(:medium)
  end

  test "shares the home page with the address of each slide" do
    get root_path(lang: :en)

    assert_image_address sliders(:home_slide).image.variant(:large)
  end

  private

  def assert_image_address(variant)
    addresses = response.parsed_body.css('meta[property="og:image"]').pluck("content")

    assert_includes addresses, polymorphic_url(variant)
  end
end
