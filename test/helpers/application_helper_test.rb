# frozen_string_literal: true

require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  setup { Slider.destroy_all }

  test "the key slide is the home page's first in the current language" do
    slide("en")
    own = slide("zh-TW")

    assert_equal own, key_slide
  end

  test "the key slide is borrowed from the other language when this one has none" do
    other = slide("en")
    slide("zh-TW", page: "night_market")

    assert_equal other, key_slide
  end

  private

  def slide(language, page: "home") = Slider.create!(language:, page:, image: fixture_file_upload("slide_1.jpg"))
end
