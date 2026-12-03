# frozen_string_literal: true

require "test_helper"

class NewsThumbnailComponentTest < ViewComponent::TestCase
  include Components::NewsData

  setup do
    @news = create_news(title: "報名即將開始", created_at: Time.zone.parse("2022-08-31"))
  end

  test "draws the image at the medium variant's size" do
    render_thumbnail

    assert_selector "img[width='770'][height='420']"
  end

  test "fits the frame to the image so the date sits on its corner" do
    render_thumbnail

    assert_selector "div.w-fit > img"
  end

  test "keeps the image within its container" do
    render_thumbnail

    assert_selector "img.max-w-full"
  end

  test "shows the month" do
    render_thumbnail

    assert_selector "time", text: "Aug"
  end

  test "shows the day" do
    render_thumbnail

    assert_selector "time", text: "31"
  end

  test "hides the month when the size is small square" do
    render_thumbnail(size: :small_square)

    assert_no_selector "time", text: "Aug"
  end

  test "hides the day when the size is small square" do
    render_thumbnail(size: :small_square)

    assert_no_selector "time", text: "31"
  end

  private

  def render_thumbnail(**options)
    with_request_url("/") { render_inline(NewsThumbnailComponent.new(news: @news, **options)) }
  end
end
