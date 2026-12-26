# frozen_string_literal: true

require "test_helper"

class SitePaletteTest < ActionDispatch::IntegrationTest
  test "colours the front with the slots the year sets" do
    sites(:main).update!(theme_brand: "#0ea5e9", theme_on_brand: "#fff")

    get root_path

    body = response.parsed_body.at_css("body[data-theme=front]")
    assert_equal "--theme-brand: #0ea5e9; --theme-on-brand: #fff", body["style"]
  end

  test "carries the year's colours into its admin" do
    sites(:main).update!(theme_brand: "#0ea5e9")
    sign_in admin_users(:admin)

    get admin_root_path

    assert_equal "--theme-brand: #0ea5e9", response.parsed_body.at_css("body[data-theme=admin]")["style"]
  end

  test "keeps the theme's own colours for a year that sets none" do
    get root_path

    assert_nil response.parsed_body.at_css("body[data-theme=front]")["style"]
  end
end
