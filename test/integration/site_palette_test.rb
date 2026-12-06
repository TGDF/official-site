# frozen_string_literal: true

require "test_helper"

class SitePaletteTest < ActionDispatch::IntegrationTest
  test "colours the front with the slots the year sets" do
    sites(:main).update!(theme_brand: "oklch(0.55 0.2 150)", theme_on_brand: "#fff")

    get root_path

    body = response.parsed_body.at_css("body[data-theme=front]")
    assert_equal "--theme-brand: oklch(0.55 0.2 150); --theme-on-brand: #fff", body["style"]
  end

  test "keeps the theme's own colours for a year that sets none" do
    get root_path

    assert_nil response.parsed_body.at_css("body[data-theme=front]")["style"]
  end
end
