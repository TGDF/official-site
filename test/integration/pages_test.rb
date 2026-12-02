# frozen_string_literal: true

require "test_helper"

class PagesTest < ActionDispatch::IntegrationTest
  test "introduces the forum with the default paragraph when the site has no description" do
    get "/"

    assert_equal I18n.t("site_introduce").gsub(%r{</?p>}, "").strip, response.parsed_body.at_css("#about .prose p")&.text
  end

  test "shows the site description as rich text" do
    sites(:main).update!(description: "<p>Site <strong>intro</strong></p>")

    get "/"

    assert_equal "intro", response.parsed_body.at_css("#about .prose strong")&.text
  end
end
