# frozen_string_literal: true

require "test_helper"

class GoogleAnalyticsTest < ActionDispatch::IntegrationTest
  test "configures the site's measurement id as a JavaScript string" do
    sites(:main).update!(google_analytics_id: "G-TEST123")

    get root_path

    script = response.parsed_body.css("script:not([src])").map(&:text).find { it.include?("gtag('config'") }
    assert_includes script, %(gtag('config', "G-TEST123");)
  end
end
