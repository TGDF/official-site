# frozen_string_literal: true

require "test_helper"

class NewsThumbnailComponentTest < ViewComponent::TestCase
  include Components::NewsData

  setup do
    @news = create_news(title: "報名即將開始", created_at: Time.zone.parse("2022-08-31"))
  end

  test "draws the image at the size its frame needs" do
    { thumb: [ 640, 360 ], large: [ 1024, 576 ] }.each do |variant, (width, height)|
      render_thumbnail(variant:)

      assert_selector "img[width='#{width}'][height='#{height}']"
    end
  end

  test "fills the frame the caller sizes with the image" do
    render_thumbnail

    assert_selector "div.relative > img.w-full"
  end

  test "shows the month" do
    render_thumbnail

    assert_selector "time", text: "Aug"
  end

  test "shows the day" do
    render_thumbnail

    assert_selector "time", text: "31"
  end

  private

  def render_thumbnail(**)
    with_request_url("/") { render_inline(NewsThumbnailComponent.new(news: @news, **)) }
  end
end
